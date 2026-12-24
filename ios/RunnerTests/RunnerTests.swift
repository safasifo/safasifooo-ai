import CoreGraphics
import CoreImage
import Foundation
import Testing

@testable import Runner

/// Rules that do not need a camera. The journal format is also checked from
/// the Dart side in test/data_test.dart.
struct RunnerTests {
  @Test func checksumMatchesTheStandard() {
    #expect(JournalCodec.crc32(Data("123456789".utf8)) == 0xCBF4_3926)
    #expect(JournalCodec.encode(1, "x", ["a": Double.nan]) == nil)
  }

  @Test func letterboxMapsBoxesBack() throws {
    let k = Letterbox(width: 1920, height: 1080, side: 640)
    // Source pixel (1056, 594), 192 by 108, seen through the letterbox.
    let cx: Double = 352.0 / 640.0
    let cy: Double = 338.0 / 640.0
    let w: Double = 64.0 / 640.0
    let h: Double = 36.0 / 640.0
    let mapped = k.toSource(cx: cx, cy: cy, w: w, h: h)
    let b = try #require(mapped)
    #expect(abs(b.x - 0.5) < 1e-9)
    #expect(abs(b.y - 0.5) < 1e-9)
    #expect(abs(b.w - 0.1) < 1e-9)
    #expect(abs(b.h - 0.1) < 1e-9)
    #expect(k.toSource(cx: 0.5, cy: 0.05, w: 0.1, h: 0.05) == nil)
  }

  @Test func thinnerKeepsTheCadence() {
    var t = FrameThinner(maxFps: 10)
    let kept = (0..<900).filter { t.accepts(Int64($0) * 1_000_000 / 30) }
    #expect(kept.count == 300)
  }

  @Test func cropStaysInside() {
    let c = Crop.around(
      CGRect(x: 1900, y: 1000, width: 20, height: 80), in: CGSize(width: 1920, height: 1080),
      aspect: 1.625)
    #expect(c.minX >= 0)
    #expect(c.minY >= 0)
    #expect(c.maxX <= 1920.001)
    #expect(c.maxY <= 1080.001)
  }

  /// Loads the bundled model for real and runs it on a blank picture.
  @Test func bundledDetectorRuns() throws {
    let engine = DetectionEngine()
    engine.load()
    #expect(engine.error == nil)
    #expect(
      engine.sha256 == "c9e661ad3b7c5e17e48dd9019601904b36eb2268545dba2e5fa10ad24dcfa3b7")
    let grey = CIImage(color: .gray).cropped(to: CGRect(x: 0, y: 0, width: 1080, height: 1920))
    #expect(try engine.detect(grey, cutoff: 0.25, iou: 0.45).isEmpty)
  }
}
