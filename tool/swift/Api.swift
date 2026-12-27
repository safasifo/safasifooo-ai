import Foundation
enum NativeState: Int {
  case idle = 0
  case preparing = 1
  case ready = 2
  case recording = 3
  case paused = 4
  case finalizing = 5
  case failed = 6
}
enum PermissionState: Int {
  case notDetermined = 0
  case granted = 1
  case reduced = 2
  case denied = 3
}
struct Capabilities {
  var camera: PermissionState
  var location: PermissionState
  var freeBytes: Int64
  var thermalLevel: Int64
  var modelReady: Bool
  var modelError: String? = nil
  var modelSha256: String? = nil
}
struct CaptureConfig {
  var height: Int64
  var fps: Int64
  var segmentSeconds: Int64
  var maxInferenceFps: Int64
  var inferenceCutoff: Double
  var iouThreshold: Double
  var liveDetection: Bool
  var recordVideo: Bool
}
struct NativeBox {
  var classId: Int64
  var confidence: Double
  var x: Double
  var y: Double
  var w: Double
  var h: Double
}
struct NativeFrame {
  var segmentId: String
  var localUs: Int64
  var durationUs: Int64
  var boxes: [NativeBox]
}
struct NativeFix {
  var utcUs: Int64
  var lat: Double
  var lon: Double
  var haccM: Double
  var altitudeM: Double? = nil
  var speedMps: Double? = nil
  var courseDeg: Double? = nil
}
struct NativeClip {
  var segmentId: String
  var relativePath: String
}
struct ThumbRequest {
  var key: String
  var clipPath: String
  var localUs: Int64
  var outPath: String
  var box: NativeBox? = nil
}
struct PhotoResult {
  var relativePath: String
  var width: Int64
  var height: Int64
  var boxes: [NativeBox]
  var captureUtcUs: Int64? = nil
  var fix: NativeFix? = nil
  var exifLat: Double? = nil
  var exifLon: Double? = nil
}
struct ZoomRange {
  var min: Double
  var max: Double
  var lenses: [Double]
}
protocol CaptureApi {
  func zoomRange() async throws -> ZoomRange
  func setZoom(factor: Double, glide: Bool) throws
  /// Root folder for all recordings. Protected and excluded from backup.
  func configure(rootPath: String) throws
  func capabilities() async throws -> Capabilities
  func requestPermissions(camera: Bool, location: Bool) async throws -> Capabilities
  /// Starts the preview. Recording has not begun when this returns.
  func prepare(config: CaptureConfig) async throws -> Capabilities
  /// Completes once the first frame is written, or the first GPS sample is
  /// accepted for a survey without video.
  func start(tripId: String, title: String) async throws
  func pause() async throws
  func resume() async throws
  /// Safe to call repeatedly.
  func stop() async throws
  /// Saves the current frame without interrupting the writer.
  func snapshot() async throws -> String
  func takePhoto(tripId: String) async throws -> PhotoResult
  func importPhoto(tripId: String, sourcePath: String) async throws -> PhotoResult
  func addNote(kind: String, text: String) throws
  /// Releases camera and location.
  func close() async throws
  /// Duration in microseconds, or null when the file cannot be decoded.
  func probeMedia(relativePath: String) async throws -> Int64?
}
protocol AnalysisApi {
  /// Decodes the clips in timestamp order and reports frames in batches
  /// through [SurveyEvents.onAnalysisFrames].
  func analyse(tripId: String, clips: [NativeClip], cutoff: Double, iou: Double, maxFps: Int64, resumeSegment: Int64, resumeLocalUs: Int64) async throws
  func cancel(tripId: String) throws
  func makeThumbnails(requests: [ThumbRequest]) async throws -> [String]
}
protocol SurveyEventsProtocol {
  @MainActor func onState(state stateArg: NativeState, tripId tripIdArg: String?, segmentId segmentIdArg: String?) async throws
  @MainActor func onFix(fix fixArg: NativeFix) async throws
  @MainActor func onPreviewFrame(frame frameArg: NativeFrame, aspect aspectArg: Double) async throws
  @MainActor func onTimer(recordedUs recordedUsArg: Int64, distanceM distanceMArg: Double) async throws
  @MainActor func onThermal(level levelArg: Int64, detectionSuspended detectionSuspendedArg: Bool) async throws
  @MainActor func onError(code codeArg: String, message messageArg: String, retryable retryableArg: Bool) async throws
  @MainActor func onAnalysisFrames(tripId tripIdArg: String, frames framesArg: [NativeFrame], progress progressArg: Double) async throws
  @MainActor func onAnalysisDone(tripId tripIdArg: String, complete completeArg: Bool) async throws
}
final class SurveyEvents: SurveyEventsProtocol {
 init(binaryMessenger: FlutterBinaryMessenger) {}

  @MainActor func onState(state stateArg: NativeState, tripId tripIdArg: String?, segmentId segmentIdArg: String?) async throws {}
  @MainActor func onFix(fix fixArg: NativeFix) async throws {}
  @MainActor func onPreviewFrame(frame frameArg: NativeFrame, aspect aspectArg: Double) async throws {}
  @MainActor func onTimer(recordedUs recordedUsArg: Int64, distanceM distanceMArg: Double) async throws {}
  @MainActor func onThermal(level levelArg: Int64, detectionSuspended detectionSuspendedArg: Bool) async throws {}
  @MainActor func onError(code codeArg: String, message messageArg: String, retryable retryableArg: Bool) async throws {}
  @MainActor func onAnalysisFrames(tripId tripIdArg: String, frames framesArg: [NativeFrame], progress progressArg: Double) async throws {}
  @MainActor func onAnalysisDone(tripId tripIdArg: String, complete completeArg: Bool) async throws {}
}
enum CaptureApiSetup { static func setUp(binaryMessenger: FlutterBinaryMessenger, api: CaptureApi?) {} }
enum AnalysisApiSetup { static func setUp(binaryMessenger: FlutterBinaryMessenger, api: AnalysisApi?) {} }
