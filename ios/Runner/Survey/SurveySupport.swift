import AVFoundation
import Flutter
import UIKit

/// Folder rules shared by all native services.
enum SurveyFiles {
  private(set) static var root = URL(fileURLWithPath: NSTemporaryDirectory())

  static func configure(_ path: String) throws {
    var url = URL(fileURLWithPath: path, isDirectory: true)
    try FileManager.default.createDirectory(
      at: url, withIntermediateDirectories: true,
      attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try url.setResourceValues(values)
    root = url
  }

  /// Rejects anything that would leave the survey folder.
  static func url(_ relative: String) throws -> URL {
    let u = root.appendingPathComponent(relative).standardizedFileURL
    guard u.path.hasPrefix(root.standardizedFileURL.path + "/") else {
      throw SurveyError.make("bad_path", "The file is outside the survey folder.")
    }
    return u
  }

  static var freeBytes: Int64 {
    let v = try? root.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
    return v?.volumeAvailableCapacityForImportantUsage ?? 0
  }
}

enum SurveyError {
  static func make(_ code: String, _ message: String) -> PigeonError {
    PigeonError(code: code, message: message, details: nil)
  }
}

/// The two clocks a recording needs. Durations use the monotonic host clock.
/// UTC is only for matching GPS samples and for display.
enum SurveyClock {
  static var hostUs: Int64 { us(CMClockGetTime(CMClockGetHostTimeClock())) }
  static var utcUs: Int64 { us(Date()) }
  static func us(_ d: Date) -> Int64 { Int64((d.timeIntervalSince1970 * 1_000_000).rounded()) }
  static func us(_ t: CMTime) -> Int64 {
    CMTimeConvertScale(t, timescale: 1_000_000, method: .roundHalfAwayFromZero).value
  }
}

/// Sends events to Dart in order on the main thread.
final class SurveyEmitter {
  private let api: SurveyEvents
  private var previewInFlight = false

  init(_ messenger: FlutterBinaryMessenger) { api = SurveyEvents(binaryMessenger: messenger) }

  private func send(_ f: @escaping @MainActor (SurveyEvents) async throws -> Void) {
    let api = api
    DispatchQueue.main.async { Task { @MainActor in try? await f(api) } }
  }

  func state(_ s: NativeState, trip: String?, segment: String? = nil) {
    send { try await $0.onState(state: s, tripId: trip, segmentId: segment) }
  }
  func fix(_ f: NativeFix) { send { try await $0.onFix(fix: f) } }
  func timer(_ us: Int64, _ metres: Double) {
    send { try await $0.onTimer(recordedUs: us, distanceM: metres) }
  }
  func thermal(_ level: Int64, suspended: Bool) {
    send { try await $0.onThermal(level: level, detectionSuspended: suspended) }
  }
  func error(_ code: String, _ message: String, retryable: Bool = true) {
    send { try await $0.onError(code: code, message: message, retryable: retryable) }
  }
  func analysis(_ trip: String, _ frames: [NativeFrame], _ progress: Double) {
    send { try await $0.onAnalysisFrames(tripId: trip, frames: frames, progress: progress) }
  }
  func analysisDone(_ trip: String, complete: Bool) {
    send { try await $0.onAnalysisDone(tripId: trip, complete: complete) }
  }

  /// Live boxes are only useful now, so a busy interface skips some.
  func preview(_ frame: NativeFrame, aspect: Double) {
    let api = api
    DispatchQueue.main.async { [weak self] in
      guard let self, !self.previewInFlight else { return }
      self.previewInFlight = true
      Task { @MainActor in
        try? await api.onPreviewFrame(frame: frame, aspect: aspect)
        self.previewInFlight = false
      }
    }
  }
}
