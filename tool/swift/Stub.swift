import Foundation
// Apple framework signatures used by the app, declared only for type-checking on Linux.
public typealias CFString = String
public typealias OSType = UInt32
public func autoreleasepool<T>(_ f: () throws -> T) rethrows -> T { try f() }
public struct FileProtectionType { public static let completeUntilFirstUserAuthentication = FileProtectionType() }
extension FileAttributeKey { public static let protectionKey = FileAttributeKey(rawValue: "p") }
extension URLResourceKey { public static let volumeAvailableCapacityForImportantUsageKey = URLResourceKey(rawValue: "v") }
extension URLResourceValues { public var volumeAvailableCapacityForImportantUsage: Int64? { 0 } }
extension ProcessInfo {
  public enum ThermalState: Int { case nominal, fair, serious, critical }
  public var thermalState: ThermalState { .nominal }
  public static let thermalStateDidChangeNotification = Notification.Name("t")
  public func performExpiringActivity(withReason: String, using block: @escaping @Sendable (Bool) -> Void) {}
}
extension NSLock { public func withLock2() {} }
public struct CGAffineTransform { public init(translationX: CGFloat, y: CGFloat) {}; public init(scaleX: CGFloat, y: CGFloat) {}; public func concatenating(_ t: CGAffineTransform) -> CGAffineTransform { t } }
// CoreMedia
public struct CMTime: Equatable { public init(value: Int64, timescale: Int32) {}; public var value: Int64 { 0 }; public var timescale: Int32 { 1 }; public var isNumeric: Bool { true }; public static let zero = CMTime(value: 0, timescale: 1); public static let positiveInfinity = CMTime(value: 0, timescale: 1) }
public typealias CMTimeScale = Int32
public struct CMTimeRange { public init(start: CMTime, duration: CMTime) {} }
public enum CMTimeRoundingMethod { case roundHalfAwayFromZero }
public func CMTimeConvertScale(_ t: CMTime, timescale: Int32, method: CMTimeRoundingMethod) -> CMTime { t }
public func CMTimeSubtract(_ a: CMTime, _ b: CMTime) -> CMTime { a }
public func CMTimeAdd(_ a: CMTime, _ b: CMTime) -> CMTime { a }
public class CMClock {}
public func CMClockGetHostTimeClock() -> CMClock { CMClock() }
public func CMClockGetTime(_ c: CMClock) -> CMTime { .zero }
public func CMSyncConvertTime(_ t: CMTime, from: CMClock, to: CMClock) -> CMTime { t }
public class CMSampleBuffer {}
public class CMFormatDescription {}
public func CMSampleBufferGetFormatDescription(_ s: CMSampleBuffer) -> CMFormatDescription? { nil }
public func CMSampleBufferGetImageBuffer(_ s: CMSampleBuffer) -> CVPixelBuffer? { nil }
public func CMSampleBufferGetPresentationTimeStamp(_ s: CMSampleBuffer) -> CMTime { .zero }
public struct CMVideoDimensions {}
// CoreVideo
public class CVPixelBuffer {}
public class CVPixelBufferPool {}
public func CVPixelBufferGetWidth(_ p: CVPixelBuffer) -> Int { 0 }
public func CVPixelBufferGetHeight(_ p: CVPixelBuffer) -> Int { 0 }
public let kCVPixelBufferPixelFormatTypeKey = "a", kCVPixelBufferWidthKey = "b", kCVPixelBufferHeightKey = "c", kCVPixelBufferIOSurfacePropertiesKey = "d"
public let kCVPixelFormatType_32BGRA: OSType = 0, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange: OSType = 1
@discardableResult public func CVPixelBufferPoolCreate(_ a: Int?, _ b: [String: Any]?, _ c: [String: Any]?, _ p: UnsafeMutablePointer<CVPixelBufferPool?>) -> Int32 { 0 }
@discardableResult public func CVPixelBufferPoolCreatePixelBuffer(_ a: Int?, _ p: CVPixelBufferPool, _ b: UnsafeMutablePointer<CVPixelBuffer?>) -> Int32 { 0 }
// CoreGraphics / CoreImage / ImageIO
public class CGColorSpace { public static let sRGB = "s"; public init?(name: String) {} ; init() {} }
public func CGColorSpaceCreateDeviceRGB() -> CGColorSpace { CGColorSpace() }
public class CGImage { public var width: Int { 0 }; public var height: Int { 0 }; public func cropping(to: CGRect) -> CGImage? { nil } }
public struct CIImageOption: Hashable { public static let applyOrientationProperty = CIImageOption() }
public class CIColor { public init(red: CGFloat, green: CGFloat, blue: CGFloat) {} }
public class CIImage { public init(cvPixelBuffer: CVPixelBuffer) {}; public init(color: CIColor) {}; public init?(data: Data, options: [CIImageOption: Any]? = nil) {}; public var extent: CGRect { .zero }; public func transformed(by: CGAffineTransform) -> CIImage { self }; public func cropped(to: CGRect) -> CIImage { self }; public func composited(over: CIImage) -> CIImage { self } }
public struct CIContextOption: Hashable { public static let cacheIntermediates = CIContextOption() }
public struct CIImageRepresentationOption: Hashable {}
public class CIContext { public init(options: [CIContextOption: Any]? = nil) {}; public func render(_ i: CIImage, to: CVPixelBuffer, bounds: CGRect, colorSpace: CGColorSpace?) {}; public func jpegRepresentation(of: CIImage, colorSpace: CGColorSpace, options: [CIImageRepresentationOption: Any] = [:]) -> Data? { nil } }
public class CGImageSource {}
public func CGImageSourceCreateWithURL(_ u: URL, _ o: [CFString: Any]?) -> CGImageSource? { nil }
public func CGImageSourceCreateWithData(_ u: Data, _ o: [CFString: Any]?) -> CGImageSource? { nil }
public func CGImageSourceGetCount(_ s: CGImageSource) -> Int { 0 }
public func CGImageSourceCopyPropertiesAtIndex(_ s: CGImageSource, _ i: Int, _ o: [CFString: Any]?) -> [String: Any]? { nil }
public func CGImageSourceCreateThumbnailAtIndex(_ s: CGImageSource, _ i: Int, _ o: [CFString: Any]?) -> CGImage? { nil }
public let kCGImageSourceCreateThumbnailFromImageAlways = "a", kCGImageSourceCreateThumbnailWithTransform = "b", kCGImageSourceThumbnailMaxPixelSize = "c", kCGImagePropertyExifDictionary = "d", kCGImagePropertyExifDateTimeOriginal = "e", kCGImagePropertyExifOffsetTimeOriginal = "f", kCGImagePropertyGPSDictionary = "g", kCGImagePropertyGPSLatitude = "h", kCGImagePropertyGPSLongitude = "i", kCGImagePropertyGPSLatitudeRef = "j", kCGImagePropertyGPSLongitudeRef = "k"
// CoreML / CryptoKit
public enum MLComputeUnits { case all }
public class MLModelConfiguration { public init() {}; public var computeUnits: MLComputeUnits = .all }
public class MLMultiArray { public var shape: [NSNumber] { [] }; public subscript(_ i: [NSNumber]) -> NSNumber { 0 } }
public class MLFeatureValue { public init(pixelBuffer: CVPixelBuffer) {}; public init(double: Double) {}; public var multiArrayValue: MLMultiArray? { nil } }
public protocol MLFeatureProvider { func featureValue(for: String) -> MLFeatureValue? }
public class MLDictionaryFeatureProvider: MLFeatureProvider { public init(dictionary: [String: Any]) throws {}; public func featureValue(for: String) -> MLFeatureValue? { nil } }
public class MLModel { public init(contentsOf: URL, configuration: MLModelConfiguration) throws {}; public class func compileModel(at: URL) throws -> URL { at }; public func prediction(from: MLFeatureProvider) throws -> MLFeatureProvider { from } }
public enum SHA256 { public static func hash<D: DataProtocol>(data: D) -> [UInt8] { [] } }
// CoreLocation
public struct CLLocationCoordinate2D { public var latitude: Double, longitude: Double }
public class CLLocation { public var coordinate: CLLocationCoordinate2D { .init(latitude: 0, longitude: 0) }; public var horizontalAccuracy: Double { 0 }; public var verticalAccuracy: Double { 0 }; public var altitude: Double { 0 }; public var speed: Double { 0 }; public var course: Double { 0 }; public var timestamp: Date { Date() }; public func distance(from: CLLocation) -> Double { 0 } }
public enum CLAuthorizationStatus { case notDetermined, restricted, denied, authorizedAlways, authorizedWhenInUse }
public enum CLAccuracyAuthorization { case fullAccuracy, reducedAccuracy }
public enum CLActivityType { case automotiveNavigation }
public let kCLLocationAccuracyBestForNavigation = -2.0, kCLDistanceFilterNone = -1.0
public protocol CLLocationManagerDelegate: AnyObject { func locationManagerDidChangeAuthorization(_ m: CLLocationManager); func locationManager(_ m: CLLocationManager, didUpdateLocations: [CLLocation]); func locationManager(_ m: CLLocationManager, didFailWithError: Error) }
public class CLLocationManager { public init() {}; public weak var delegate: CLLocationManagerDelegate?; public var desiredAccuracy = 0.0, distanceFilter = 0.0; public var activityType = CLActivityType.automotiveNavigation; public var pausesLocationUpdatesAutomatically = true; public var authorizationStatus: CLAuthorizationStatus { .denied }; public var accuracyAuthorization: CLAccuracyAuthorization { .fullAccuracy }; public func requestWhenInUseAuthorization() {}; public func startUpdatingLocation() {}; public func stopUpdatingLocation() {} }
// UIKit
public enum UIInterfaceOrientation { case unknown, portrait, portraitUpsideDown, landscapeLeft, landscapeRight }
@preconcurrency @MainActor open class CALayer {}
@preconcurrency @MainActor open class UIColor { public static let black = UIColor() }
@preconcurrency @MainActor open class UIView { public init(frame: CGRect) {}; open class var layerClass: AnyClass { CALayer.self }; public var layer: CALayer { CALayer() }; open func layoutSubviews() {}; public var window: UIWindow? { nil }; public var backgroundColor: UIColor? }
@preconcurrency @MainActor public class UIWindow { public var windowScene: UIWindowScene? { nil } }
@preconcurrency @MainActor public class UIScene: Hashable { nonisolated public static func == (a: UIScene, b: UIScene) -> Bool { true }; nonisolated public func hash(into h: inout Hasher) {} }
public final class UIWindowScene: UIScene { public var interfaceOrientation: UIInterfaceOrientation { .portrait } }
@preconcurrency @MainActor public class UIApplication { public static let shared = UIApplication(); public var connectedScenes: Set<UIScene> { [] }; public var isIdleTimerDisabled = false; nonisolated public static let didEnterBackgroundNotification = Notification.Name("b"); public struct LaunchOptionsKey: Hashable {} }
@preconcurrency @MainActor public class UIDevice { public static let current = UIDevice(); nonisolated public static let orientationDidChangeNotification = Notification.Name("o"); public func beginGeneratingDeviceOrientationNotifications() {}; public func endGeneratingDeviceOrientationNotifications() {} }
public class UIImage { public init(cgImage: CGImage) {}; public func draw(in: CGRect) {} }
public class UIGraphicsImageRendererFormat { public init() {}; public var scale: CGFloat = 1; public var opaque = false }
public class UIGraphicsImageRendererContext {}
public class UIGraphicsImageRenderer { public init(size: CGSize, format: UIGraphicsImageRendererFormat) {}; public func jpegData(withCompressionQuality: CGFloat, actions: (UIGraphicsImageRendererContext) -> Void) -> Data { Data() } }
// AVFoundation
public struct AVMediaType { public static let video = AVMediaType() }
public struct AVFileType { public static let mov = AVFileType() }
public struct AVVideoCodecType { public static let hevc = AVVideoCodecType(), h264 = AVVideoCodecType(), jpeg = AVVideoCodecType() }
public let AVVideoCodecKey = "a", AVVideoWidthKey = "b", AVVideoHeightKey = "c", AVVideoCompressionPropertiesKey = "d", AVVideoAverageBitRateKey = "e", AVVideoMaxKeyFrameIntervalDurationKey = "f", AVURLAssetPreferPreciseDurationAndTimingKey = "g"
public enum AVCaptureVideoOrientation { case portrait, portraitUpsideDown, landscapeRight, landscapeLeft }
open class AVCaptureConnection { public var videoRotationAngle: CGFloat = 0; public func isVideoRotationAngleSupported(_ a: CGFloat) -> Bool { true }; public var isVideoOrientationSupported: Bool { true }; public var videoOrientation = AVCaptureVideoOrientation.portrait }
open class AVCaptureOutput { public func connection(with: AVMediaType) -> AVCaptureConnection? { nil } }
public protocol AVCaptureVideoDataOutputSampleBufferDelegate: AnyObject { func captureOutput(_ output: AVCaptureOutput, didOutput s: CMSampleBuffer, from c: AVCaptureConnection); func captureOutput(_ output: AVCaptureOutput, didDrop s: CMSampleBuffer, from c: AVCaptureConnection) }
public class AVCaptureVideoDataOutput: AVCaptureOutput { public override init() {}; public var videoSettings: [String: Any]! = [:]; public var alwaysDiscardsLateVideoFrames = true; public func setSampleBufferDelegate(_ d: AVCaptureVideoDataOutputSampleBufferDelegate?, queue: DispatchQueue?) {} }
public class AVCapturePhoto { public func fileDataRepresentation() -> Data? { nil } }
public protocol AVCapturePhotoCaptureDelegate: AnyObject { func photoOutput(_ o: AVCapturePhotoOutput, didFinishProcessingPhoto p: AVCapturePhoto, error: Error?) }
public class AVCapturePhotoSettings { public init(format: [String: Any]?) {}; public var maxPhotoDimensions = CMVideoDimensions(); public var photoQualityPrioritization = AVCapturePhotoOutput.QualityPrioritization.balanced }
public class AVCapturePhotoOutput: AVCaptureOutput { public enum QualityPrioritization { case speed, balanced, quality }; public override init() {}; public var maxPhotoQualityPrioritization = QualityPrioritization.balanced; public var maxPhotoDimensions = CMVideoDimensions(); public func capturePhoto(with: AVCapturePhotoSettings, delegate: AVCapturePhotoCaptureDelegate) {} }
open class AVCaptureInput {}
public struct AVFrameRateRange { public var minFrameRate: Double { 0 }; public var maxFrameRate: Double { 0 } }
public class AVCaptureDevice { public enum DeviceType { case builtInWideAngleCamera, builtInTripleCamera, builtInDualWideCamera, builtInDualCamera }; public var deviceType: DeviceType { .builtInWideAngleCamera }; public var constituentDevices: [AVCaptureDevice] { [] }; public var virtualDeviceSwitchOverVideoZoomFactors: [NSNumber] { [] }; public var minAvailableVideoZoomFactor: CGFloat { 1 }; public var maxAvailableVideoZoomFactor: CGFloat { 1 }; public var videoZoomFactor: CGFloat = 1; public var isRampingVideoZoom: Bool { false }; public func cancelVideoZoomRamp() {}; public func ramp(toVideoZoomFactor: CGFloat, withRate: Float) {}; public enum Position { case back }; public enum FocusMode { case continuousAutoFocus, locked }
  public class Format { public var supportedMaxPhotoDimensions: [CMVideoDimensions] { [] }; public var videoSupportedFrameRateRanges: [AVFrameRateRange] { [] } }
  public var activeFormat: Format { Format() }; public var activeVideoMinFrameDuration = CMTime.zero, activeVideoMaxFrameDuration = CMTime.zero; public var focusMode = FocusMode.locked; public func isFocusModeSupported(_ m: FocusMode) -> Bool { true }; public func lockForConfiguration() throws {}; public func unlockForConfiguration() {}
  public enum Auth { case authorized, notDetermined, denied, restricted }
  public class func authorizationStatus(for: AVMediaType) -> Auth { .denied }; public class func requestAccess(for: AVMediaType) async -> Bool { true }
  public class func `default`(_ t: DeviceType, for: AVMediaType?, position: Position) -> AVCaptureDevice? { nil } }
public class AVCaptureDeviceInput: AVCaptureInput { public init(device: AVCaptureDevice) throws {} }
public class AVCaptureSession { public init() {}; public struct Preset { public static let hd1920x1080 = Preset(), hd1280x720 = Preset() }; public var sessionPreset = Preset.hd1280x720; public func canSetSessionPreset(_ p: Preset) -> Bool { true }; public func beginConfiguration() {}; public func commitConfiguration() {}; public var inputs: [AVCaptureInput] { [] }; public func canAddInput(_ i: AVCaptureInput) -> Bool { true }; public func canAddOutput(_ i: AVCaptureOutput) -> Bool { true }; public func addInput(_ i: AVCaptureInput) {}; public func addOutput(_ i: AVCaptureOutput) {}; public var isRunning: Bool { false }; public func startRunning() {}; public func stopRunning() {}; public var synchronizationClock: CMClock? { nil } }
extension NSNotification.Name { public static let AVCaptureSessionWasInterrupted = Notification.Name("x"), AVCaptureSessionInterruptionEnded = Notification.Name("y"), AVCaptureSessionRuntimeError = Notification.Name("z") }
@preconcurrency @MainActor public class AVCaptureVideoPreviewLayer: CALayer { public var session: AVCaptureSession?; public enum G { case resizeAspectFill }; public var videoGravity = G.resizeAspectFill; public var connection: AVCaptureConnection? { nil } }
public class AVAssetTrack { public var nominalFrameRate: Float { 0 } }
open class AVAsset { public func tracks(withMediaType: AVMediaType) -> [AVAssetTrack] { [] }; public var duration: CMTime { .zero }; public func load<A, B>(_ a: AVAsyncProperty<A>, _ b: AVAsyncProperty<B>) async throws -> (A, B) { fatalError() } }
public struct AVAsyncProperty<T> {}
extension AVAsyncProperty where T == Bool { public static var isPlayable: AVAsyncProperty<Bool> { .init() } }
extension AVAsyncProperty where T == CMTime { public static var duration: AVAsyncProperty<CMTime> { .init() } }
public class AVURLAsset: AVAsset { public init(url: URL, options: [String: Any]? = nil) {} }
public class AVAssetReaderTrackOutput { public init(track: AVAssetTrack, outputSettings: [String: Any]?) {}; public var alwaysCopiesSampleData = true; public func copyNextSampleBuffer() -> CMSampleBuffer? { nil } }
public class AVAssetReader { public enum Status { case failed, completed }; public init(asset: AVAsset) throws {}; public func add(_ o: AVAssetReaderTrackOutput) {}; public var timeRange = CMTimeRange(start: .zero, duration: .zero); public func startReading() -> Bool { true }; public var error: Error? { nil }; public var status: Status { .completed }; public func cancelReading() {} }
public class AVAssetImageGenerator { public init(asset: AVAsset) {}; public var requestedTimeToleranceBefore = CMTime.zero, requestedTimeToleranceAfter = CMTime.zero; public func image(at: CMTime) async throws -> (image: CGImage, actualTime: CMTime) { fatalError() } }
public class AVAssetWriterInput { public init(mediaType: AVMediaType, outputSettings: [String: Any]?, sourceFormatHint: CMFormatDescription?) {}; public var expectsMediaDataInRealTime = false; public var isReadyForMoreMediaData: Bool { true }; public func append(_ s: CMSampleBuffer) -> Bool { true }; public func markAsFinished() {} }
public class AVAssetWriter { public enum Status { case unknown, writing, completed, failed, cancelled }; public init(outputURL: URL, fileType: AVFileType) throws {}; public var movieFragmentInterval = CMTime.zero; public func canApply(outputSettings: [String: Any]?, forMediaType: AVMediaType) -> Bool { true }; public func canAdd(_ i: AVAssetWriterInput) -> Bool { true }; public func add(_ i: AVAssetWriterInput) {}; public func startWriting() -> Bool { true }; public func startSession(atSourceTime: CMTime) {}; public func endSession(atSourceTime: CMTime) {}; public func finishWriting() async {}; public var status: Status { .writing }; public var error: Error? { nil } }
// Flutter
public protocol FlutterBinaryMessenger {}
public class FlutterDartProject { public class func lookupKey(forAsset: String) -> String { forAsset } }
public protocol FlutterPlatformView { func view() -> UIView }
@preconcurrency @MainActor public protocol FlutterPlatformViewFactory { func create(withFrame: CGRect, viewIdentifier: Int64, arguments: Any?) -> FlutterPlatformView }
@preconcurrency @MainActor public protocol FlutterPluginRegistrar { func messenger() -> FlutterBinaryMessenger; func register(_ f: FlutterPlatformViewFactory, withId: String) }
@preconcurrency @MainActor public protocol FlutterPluginRegistry { func registrar(forPlugin: String) -> FlutterPluginRegistrar? }
// Pigeon output, reduced to what callers see.
public final class PigeonError: Error { public init(code: String, message: String?, details: Any?) {} }
