import Foundation

enum Crop {
  /// Rectangle of the given shape around a box with some surroundings, kept
  /// inside the picture.
  static func around(_ box: CGRect, in full: CGSize, aspect: CGFloat) -> CGRect {
    var w = max(box.width * 1.5, 48), h = max(box.height * 1.5, 48 / aspect)
    if w / h < aspect { w = h * aspect } else { h = w / aspect }
    let k = min(1, full.width / w, full.height / h)
    w *= k
    h *= k
    let x = min(max(0, box.midX - w / 2), full.width - w)
    let y = min(max(0, box.midY - h / 2), full.height - h)
    return CGRect(x: x, y: y, width: w, height: h)
  }
}
