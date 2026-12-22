import Foundation

/// Writes `crc32hex<space>json\n` lines. Must stay identical to the Dart
/// reader in lib/data/journal.dart. Pure Foundation, so it is unit-tested on
/// any platform with a Swift toolchain.
enum JournalCodec {
  static let schemaVersion = 1

  private static let table: [UInt32] = (0..<256).map { i in
    var c = UInt32(i)
    for _ in 0..<8 { c = c & 1 == 1 ? 0xEDB8_8320 ^ (c >> 1) : c >> 1 }
    return c
  }

  static func crc32(_ data: Data) -> UInt32 {
    var c: UInt32 = 0xFFFF_FFFF
    for b in data { c = table[Int((c ^ UInt32(b)) & 0xFF)] ^ (c >> 8) }
    return c ^ 0xFFFF_FFFF
  }

  /// Returns nil when a value cannot be stored as JSON, such as NaN.
  static func encode(_ sequence: Int, _ kind: String, _ data: [String: Any]) -> Data? {
    var body = data
    body["v"] = schemaVersion
    body["n"] = sequence
    body["k"] = kind
    guard JSONSerialization.isValidJSONObject(body),
      let json = try? JSONSerialization.data(withJSONObject: body, options: [.sortedKeys])
    else { return nil }
    var line = Data(String(format: "%08x ", crc32(json)).utf8)
    line.append(json)
    line.append(0x0A)
    return line
  }
}

/// Append-only file of one trip. All calls are serialised.
final class JournalWriter {
  private let handle: FileHandle
  private let queue = DispatchQueue(label: "survey.journal", qos: .userInitiated)
  private var sequence = 0
  private var lastSync = DispatchTime.now()
  private var closed = false

  init(url: URL) throws {
    try FileManager.default.createDirectory(
      at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    guard FileManager.default.createFile(atPath: url.path, contents: nil) else {
      throw CocoaError(.fileWriteUnknown)
    }
    handle = try FileHandle(forWritingTo: url)
  }

  /// State changes are forced to disk at once. Samples are flushed about once
  /// a second, so a crash loses at most that much telemetry.
  func add(_ kind: String, _ data: [String: Any], sync: Bool = false) {
    queue.async { [self] in
      guard !closed, let line = JournalCodec.encode(sequence + 1, kind, data) else { return }
      do {
        try handle.write(contentsOf: line)
        sequence += 1
        let now = DispatchTime.now()
        if sync || now.uptimeNanoseconds - lastSync.uptimeNanoseconds > 1_000_000_000 {
          try handle.synchronize()
          lastSync = now
        }
      } catch {
        // The sequence did not advance. The next record reuses it, and the
        // reader stops at a damaged line instead of guessing.
      }
    }
  }

  func close() {
    queue.sync {
      guard !closed else { return }
      closed = true
      try? handle.synchronize()
      try? handle.close()
    }
  }
}
