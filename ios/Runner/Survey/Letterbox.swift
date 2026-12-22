import Foundation

/// Fits an upright image into the square model input and maps boxes back.
/// Pure arithmetic, so it is unit-tested without Core ML.
struct Letterbox {
  let source: (w: Double, h: Double)
  let side: Double
  let scale: Double
  let padX: Double
  let padY: Double

  init(width: Double, height: Double, side: Double) {
    source = (width, height)
    self.side = side
    scale = min(side / width, side / height)
    padX = (side - width * scale) / 2
    padY = (side - height * scale) / 2
  }

  /// Converts a centre-based box, normalised to the model input, into a
  /// top-left box normalised to the source. Nil when nothing is left of it.
  func toSource(cx: Double, cy: Double, w: Double, h: Double) -> (
    x: Double, y: Double, w: Double, h: Double
  )? {
    func clamp(_ v: Double) -> Double { min(1, max(0, v)) }
    let iw = source.w * scale, ih = source.h * scale
    let l = clamp(((cx - w / 2) * side - padX) / iw)
    let r = clamp(((cx + w / 2) * side - padX) / iw)
    let t = clamp(((cy - h / 2) * side - padY) / ih)
    let b = clamp(((cy + h / 2) * side - padY) / ih)
    guard r - l > 0.0005, b - t > 0.0005 else { return nil }
    return (l, t, r - l, b - t)
  }
}

/// Picks the frames that are analysed when the source is faster than needed.
struct FrameThinner {
  let minStepUs: Int64
  private var next: Int64 = .min

  init(maxFps: Int64) {
    minStepUs = maxFps <= 0 ? 0 : 1_000_000 / maxFps
  }

  /// Keeps an even cadence: a late frame does not push all later ones back.
  mutating func accepts(_ us: Int64) -> Bool {
    if next == .min { next = us }
    // Half a millisecond absorbs rounding in the presentation times.
    guard us + 500 >= next else { return false }
    next += minStepUs
    if next <= us { next = us + minStepUs }
    return true
  }
}
