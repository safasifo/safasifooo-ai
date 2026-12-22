import Foundation
func check(_ ok: Bool, _ m: String) { print(ok ? "ok   \(m)" : "FAIL \(m)"); if !ok { exitCode = 1 } }
var exitCode: Int32 = 0
check(JournalCodec.crc32(Data("123456789".utf8)) == 0xCBF43926, "CRC-32 check value")
check(JournalCodec.encode(1, "x", ["a": Double.nan]) == nil, "NaN is refused")
let l = Letterbox(width: 1080, height: 1920, side: 640)
check(abs(l.scale - 1/3) < 1e-9 && l.padX == 140 && l.padY == 0, "portrait letterbox")
if let b = l.toSource(cx: 0.5, cy: 0.5, w: 0.5625, h: 1) { check(abs(b.x) < 1e-9 && abs(b.w - 1) < 1e-9 && abs(b.h - 1) < 1e-9, "full frame maps back") } else { check(false, "full frame") }
let k = Letterbox(width: 1920, height: 1080, side: 640)
// a 192x108 px box at (960,540)..(1152,648)
let cx = (1056.0 / 3) / 640, cy = (594.0 / 3 + 140) / 640
if let b = k.toSource(cx: cx, cy: cy, w: 64.0 / 640, h: 36.0 / 640) { check(abs(b.x - 0.5) < 1e-9 && abs(b.y - 0.5) < 1e-9 && abs(b.w - 0.1) < 1e-9 && abs(b.h - 0.1) < 1e-9, "landscape box maps back") } else { check(false, "landscape") }
check(k.toSource(cx: 0.5, cy: 0.05, w: 0.1, h: 0.05) == nil, "box inside the padding is dropped")
var t = FrameThinner(maxFps: 10); var n = 0
for i in 0..<900 { if t.accepts(Int64(i) * 1_000_000 / 30) { n += 1 } }
check(n == 300, "30 fps thinned to 10 fps over 30 s: \(n)")
var u = FrameThinner(maxFps: 12); n = 0
for i in 0..<900 { if u.accepts(Int64(i) * 1_000_000 / 30) { n += 1 } }
check(n >= 340 && n <= 361, "12 fps cadence: \(n)")
var g = FrameThinner(maxFps: 10); _ = g.accepts(0)
check(g.accepts(5_000_000) && !g.accepts(5_050_000) && g.accepts(5_100_000), "recovers after a pause")
let full = CGSize(width: 1920, height: 1080)
for b in [CGRect(x: 0, y: 0, width: 10, height: 10), CGRect(x: 1900, y: 1000, width: 20, height: 80), CGRect(x: 0, y: 0, width: 1920, height: 1080)] {
  let c = Crop.around(b, in: full, aspect: 1.625)
  check(c.minX >= 0 && c.minY >= 0 && c.maxX <= 1920.001 && c.maxY <= 1080.001 && abs(c.width / c.height - 1.625) < 1e-6, "crop stays inside \(b)")
}
// A journal for the Dart side to read.
let trip = "swift-trip"; let seg = "\(trip)-s0"; let t0: Int64 = 1_780_000_000_000_000
let w = try! JournalWriter(url: URL(fileURLWithPath: CommandLine.arguments[1]))
w.add("tripStart", ["trip": trip, "mode": "video", "title": "Straße \"قف\" / test\n", "utcUs": t0], sync: true)
w.add("segStart", ["seg": seg, "path": "trips/swift-trip/clip-0.mov", "hostUs": Int64(5_000_000), "utcUs": t0, "cont": 0, "width": 1080, "height": 1920, "rotation": 0, "ptsValue": Int64(3), "timescale": Int64(600)], sync: true)
for i in 0...10 {
  w.add("fix", ["seg": seg, "utcUs": t0 + Int64(i) * 1_000_000, "lat": 25.2 + Double(i) * 1e-4, "lon": 55.27, "hacc": 4.7, "speed": 11.1, "course": 0.0])
  w.add("frame", ["seg": seg, "us": Int64(i) * 100_000, "dur": Int64(33_333), "d": [[Int64(2), 0.91234, 0.1, 0.2, 0.3, 0.25] as [Any]]])
}
w.add("snapshot", ["seg": seg, "us": Int64(400_000), "path": "trips/swift-trip/photo-1.jpg"], sync: true)
w.add("segEnd", ["seg": seg, "durUs": Int64(10_500_000)], sync: true)
w.add("tripEnd", ["utcUs": t0 + 11_000_000], sync: true)
w.close(); w.add("late", [:])
exit(exitCode)
