import CoreImage
import CoreML
import CoreVideo
import CryptoKit
import Flutter
import Foundation

/// Runs the bundled detector. This is the only file that knows the model, so
/// another one can replace it without changes elsewhere.
final class DetectionEngine {
  static let shared = DetectionEngine()

  /// COCO classes used by the app. Keep in step with AssetClass in Dart.
  private static let classes: Set<Int> = [0, 1, 2, 3, 5, 7, 9, 10, 11, 13]
  private static let side = 640

  private let lock = NSLock()
  private var model: MLModel?
  private var pool: CVPixelBufferPool?
  private(set) var error: String?
  private(set) var sha256: String?
  private let context = CIContext(options: [.cacheIntermediates: false])

  var ready: Bool { lock.withLock { model != nil } }

  /// Compiles the model once and keeps the result in the caches folder.
  func load() {
    lock.lock()
    defer { lock.unlock() }
    guard model == nil else { return }
    do {
      let key = FlutterDartProject.lookupKey(forAsset: "assets/models/yolo11n.mlpackage")
      guard let source = Bundle.main.url(forResource: key, withExtension: nil) else {
        error = "The detector is missing from this build."
        return
      }
      let weights = source.appendingPathComponent("Data/com.apple.CoreML/weights/weight.bin")
      let hash = SHA256.hash(data: try Data(contentsOf: weights, options: .mappedIfSafe))
        .map { String(format: "%02x", $0) }.joined()
      sha256 = hash
      let caches = try FileManager.default.url(
        for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
      let compiled = caches.appendingPathComponent("detector-\(hash.prefix(16)).mlmodelc")
      if !FileManager.default.fileExists(atPath: compiled.path) {
        let fresh = try MLModel.compileModel(at: source)
        try FileManager.default.moveItem(at: fresh, to: compiled)
      }
      let config = MLModelConfiguration()
      config.computeUnits = .all
      do {
        model = try MLModel(contentsOf: compiled, configuration: config)
      } catch {
        // A damaged cache is rebuilt on the next attempt.
        try? FileManager.default.removeItem(at: compiled)
        throw error
      }
      error = nil
    } catch {
      self.error = "The detector could not be loaded: \(error.localizedDescription)"
    }
  }

  /// Boxes for an upright image, normalised to it.
  func detect(_ image: CIImage, cutoff: Double, iou: Double) throws -> [NativeBox] {
    let model = lock.withLock { self.model }
    guard let model else {
      throw SurveyError.make("missing_model", error ?? "The detector is not ready.")
    }
    let e = image.extent
    let box = Letterbox(width: e.width, height: e.height, side: Double(Self.side))
    let input = try render(image, box)
    let out = try model.prediction(
      from: MLDictionaryFeatureProvider(dictionary: [
        "image": MLFeatureValue(pixelBuffer: input),
        "iouThreshold": MLFeatureValue(double: iou),
        "confidenceThreshold": MLFeatureValue(double: cutoff),
      ]))
    guard let conf = out.featureValue(for: "confidence")?.multiArrayValue,
      let coord = out.featureValue(for: "coordinates")?.multiArrayValue
    else { throw SurveyError.make("bad_model", "The detector returned an unknown format.") }
    guard conf.shape.count == 2, coord.shape.count == 2 else { return [] }
    let n = conf.shape[0].intValue, k = conf.shape[1].intValue
    var boxes: [NativeBox] = []
    for i in 0..<n {
      var best = 0, score = -Double.infinity
      for c in 0..<k {
        let v = conf[[i, c] as [NSNumber]].doubleValue
        if v > score {
          score = v
          best = c
        }
      }
      guard score >= cutoff, Self.classes.contains(best) else { continue }
      let v = (0..<4).map { coord[[i, $0] as [NSNumber]].doubleValue }
      guard let b = box.toSource(cx: v[0], cy: v[1], w: v[2], h: v[3]) else { continue }
      boxes.append(
        NativeBox(classId: Int64(best), confidence: score, x: b.x, y: b.y, w: b.w, h: b.h))
    }
    return boxes
  }

  /// Draws the image centred on grey, as the model saw it in training.
  private func render(_ image: CIImage, _ box: Letterbox) throws -> CVPixelBuffer {
    let side = Self.side
    let shared = try lock.withLock { () throws -> CVPixelBufferPool in
      if let ready = self.pool { return ready }
      var p: CVPixelBufferPool?
      CVPixelBufferPoolCreate(
        nil, nil,
        [
          kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_32BGRA,
          kCVPixelBufferWidthKey: side, kCVPixelBufferHeightKey: side,
          kCVPixelBufferIOSurfacePropertiesKey: [String: Any](),
        ] as CFDictionary, &p)
      guard let p else { throw SurveyError.make("no_memory", "Not enough memory to detect objects.") }
      self.pool = p
      return p
    }
    var buffer: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(nil, shared, &buffer)
    guard let buffer else {
      throw SurveyError.make("no_memory", "Not enough memory to detect objects.")
    }
    let moved = image.transformed(
      by: CGAffineTransform(translationX: -image.extent.minX, y: -image.extent.minY)
        .concatenating(CGAffineTransform(scaleX: box.scale, y: box.scale))
        .concatenating(CGAffineTransform(translationX: box.padX, y: box.padY)))
    let full = CGRect(x: 0, y: 0, width: side, height: side)
    let grey = CIImage(color: CIColor(red: 114 / 255, green: 114 / 255, blue: 114 / 255))
      .cropped(to: full)
    context.render(
      moved.composited(over: grey), to: buffer, bounds: full,
      colorSpace: CGColorSpaceCreateDeviceRGB())
    return buffer
  }

  /// JPEG of a camera frame. Used for snapshots.
  func jpeg(_ image: CIImage) -> Data? {
    context.jpegRepresentation(of: image, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
  }
}
