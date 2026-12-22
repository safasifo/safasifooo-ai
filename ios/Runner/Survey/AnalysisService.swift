import AVFoundation
import CoreImage
import ImageIO
import UIKit

/// Finds objects in finished clips and makes thumbnails. Runs behind an
/// active recording, never in competition with it.
final class AnalysisService: AnalysisApi {
  private let capture: CaptureService
  private let emit: SurveyEmitter
  private let engine = DetectionEngine.shared
  private let queue = DispatchQueue(label: "survey.analysis", qos: .utility)
  private let lock = NSLock()
  private var cancelled: Set<String> = []

  init(capture: CaptureService, emit: SurveyEmitter) {
    self.capture = capture
    self.emit = emit
  }

  func cancel(tripId: String) throws { _ = lock.withLock { cancelled.insert(tripId) } }
  private func isCancelled(_ id: String) -> Bool { lock.withLock { cancelled.contains(id) } }

  /// Returns once the work is accepted. Results arrive as events.
  func analyse(
    tripId: String, clips: [NativeClip], cutoff: Double, iou: Double, maxFps: Int64,
    resumeSegment: Int64, resumeLocalUs: Int64
  ) async throws {
    lock.withLock { _ = cancelled.remove(tripId) }
    engine.load()
    guard engine.ready else {
      throw SurveyError.make("missing_model", engine.error ?? "The detector is not ready.")
    }
    queue.async {
      var ok = true
      for (i, clip) in clips.enumerated() where i >= resumeSegment {
        if self.isCancelled(tripId) {
          ok = false
          break
        }
        do {
          try self.run(
            clip, trip: tripId, cutoff: cutoff, iou: iou, maxFps: maxFps,
            from: i == Int(resumeSegment) ? resumeLocalUs : 0,
            progress: { (Double(i) + $0) / Double(clips.count) })
        } catch {
          // One unreadable clip does not discard the others.
          ok = false
        }
      }
      self.emit.analysisDone(tripId, complete: ok && !self.isCancelled(tripId))
    }
  }

  private func run(
    _ clip: NativeClip, trip: String, cutoff: Double, iou: Double, maxFps: Int64, from: Int64,
    progress: (Double) -> Double
  ) throws {
    let asset = AVURLAsset(url: try SurveyFiles.url(clip.relativePath))
    guard let track = asset.tracks(withMediaType: .video).first else {
      throw SurveyError.make("decoder_failure", "The clip has no video.")
    }
    let reader = try AVAssetReader(asset: asset)
    let out = AVAssetReaderTrackOutput(
      track: track,
      outputSettings: [
        kCVPixelBufferPixelFormatTypeKey as String:
          kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
      ])
    out.alwaysCopiesSampleData = false
    reader.add(out)
    if from > 0 {
      reader.timeRange = CMTimeRange(
        start: CMTime(value: from, timescale: 1_000_000), duration: .positiveInfinity)
    }
    guard reader.startReading() else {
      throw reader.error ?? SurveyError.make("decoder_failure", "The clip cannot be decoded.")
    }
    let total = max(1, SurveyClock.us(asset.duration))
    let step = track.nominalFrameRate > 0 ? Int64(1_000_000 / track.nominalFrameRate) : 33_333
    var thin = FrameThinner(maxFps: maxFps)
    var batch: [NativeFrame] = []
    var last: Int64 = 0
    while !isCancelled(trip), let sample = out.copyNextSampleBuffer() {
      while capture.isRecording, !isCancelled(trip) { Thread.sleep(forTimeInterval: 0.5) }
      let us = SurveyClock.us(CMSampleBufferGetPresentationTimeStamp(sample))
      guard thin.accepts(us), let pixels = CMSampleBufferGetImageBuffer(sample) else { continue }
      try autoreleasepool {
        let boxes = try engine.detect(CIImage(cvPixelBuffer: pixels), cutoff: cutoff, iou: iou)
        batch.append(
          NativeFrame(segmentId: clip.segmentId, localUs: us, durationUs: step, boxes: boxes))
      }
      last = us
      if batch.count >= 40 {
        emit.analysis(trip, batch, progress(Double(us) / Double(total)))
        batch.removeAll(keepingCapacity: true)
      }
    }
    if !batch.isEmpty { emit.analysis(trip, batch, progress(Double(last) / Double(total))) }
    if reader.status == .failed {
      throw reader.error ?? SurveyError.make("decoder_failure", "The clip cannot be decoded.")
    }
    reader.cancelReading()
  }

  /// Returns the keys whose picture was written.
  func makeThumbnails(requests: [ThumbRequest]) async throws -> [String] {
    var done: [String] = []
    for (path, group) in Dictionary(grouping: requests, by: \.clipPath) {
      guard let url = try? SurveyFiles.url(path) else { continue }
      if path.hasSuffix(".jpg") {
        guard let image = Self.photo(url) else { continue }
        for r in group where Self.write(image, r) { done.append(r.key) }
        continue
      }
      let g = AVAssetImageGenerator(asset: AVURLAsset(url: url))
      g.requestedTimeToleranceBefore = .zero
      g.requestedTimeToleranceAfter = .zero
      for r in group.sorted(by: { $0.localUs < $1.localUs }) {
        let t = CMTime(value: r.localUs, timescale: 1_000_000)
        guard let image = try? await g.image(at: t).image else { continue }
        if Self.write(image, r) { done.append(r.key) }
      }
    }
    return done
  }

  private static func photo(_ url: URL) -> CGImage? {
    guard let s = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
    return CGImageSourceCreateThumbnailAtIndex(
      s, 0,
      [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: 2400,
      ] as CFDictionary)
  }

  private static let size = CGSize(width: 390, height: 240)

  private static func write(_ image: CGImage, _ r: ThumbRequest) -> Bool {
    let full = CGSize(width: image.width, height: image.height)
    var crop = CGRect(origin: .zero, size: full)
    if let b = r.box {
      crop = Crop.around(
        CGRect(
          x: b.x * full.width, y: b.y * full.height, width: b.w * full.width,
          height: b.h * full.height),
        in: full, aspect: size.width / size.height)
    }
    guard let part = image.cropping(to: crop.integral) else { return false }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    let data = UIGraphicsImageRenderer(size: size, format: format).jpegData(
      withCompressionQuality: 0.82
    ) { _ in
      // Fills the frame for the cover, whose shape differs from the crop's.
      let k = max(size.width / CGFloat(part.width), size.height / CGFloat(part.height))
      let w = CGFloat(part.width) * k, h = CGFloat(part.height) * k
      UIImage(cgImage: part).draw(
        in: CGRect(x: (size.width - w) / 2, y: (size.height - h) / 2, width: w, height: h))
    }
    guard let url = try? SurveyFiles.url(r.outPath) else { return false }
    do {
      try FileManager.default.createDirectory(
        at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
      try data.write(to: url, options: .atomic)
      return true
    } catch { return false }
  }
}
