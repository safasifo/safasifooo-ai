import AVFoundation
import Flutter
import UIKit

/// Creates the native services and connects them to Dart.
@MainActor enum SurveyPlugin {
  private static var capture: CaptureService?
  private static var analysis: AnalysisService?

  static func register(with registry: FlutterPluginRegistry) {
    guard capture == nil, let r = registry.registrar(forPlugin: "SurveyPlugin") else { return }
    let emit = SurveyEmitter(r.messenger())
    let c = CaptureService(location: LocationService(), emit: emit)
    let a = AnalysisService(capture: c, emit: emit)
    CaptureApiSetup.setUp(binaryMessenger: r.messenger(), api: c)
    AnalysisApiSetup.setUp(binaryMessenger: r.messenger(), api: a)
    r.register(PreviewFactory(c.session), withId: "safasifooo/preview")
    capture = c
    analysis = a
  }
}

final class PreviewFactory: NSObject, FlutterPlatformViewFactory {
  private let session: AVCaptureSession
  init(_ session: AVCaptureSession) { self.session = session }
  func create(
    withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?
  ) -> FlutterPlatformView { CameraPreview(frame, session) }
}

final class CameraPreview: NSObject, FlutterPlatformView {
  private let content: PreviewView
  init(_ frame: CGRect, _ session: AVCaptureSession) {
    content = PreviewView(frame: frame)
    super.init()
    content.backgroundColor = .black
    content.preview.session = session
    // The boxes are drawn with the same "cover" rule in Dart.
    content.preview.videoGravity = .resizeAspectFill
  }
  func view() -> UIView { content }
}

final class PreviewView: UIView {
  override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
  var preview: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
  override func layoutSubviews() {
    super.layoutSubviews()
    if let o = window?.windowScene?.interfaceOrientation, o != .unknown {
      preview.connection?.turn(to: o)
    }
  }
}
