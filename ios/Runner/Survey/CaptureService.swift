import AVFoundation
import CoreImage
import CoreLocation
import ImageIO
import UIKit

extension UIInterfaceOrientation {
  /// Angle that makes the rear camera upright in this orientation.
  fileprivate var cameraAngle: CGFloat {
    switch self {
    case .landscapeRight: return 0
    case .landscapeLeft: return 180
    case .portraitUpsideDown: return 270
    default: return 90
    }
  }
}

extension AVCaptureConnection {
  func turn(to o: UIInterfaceOrientation) {
    if #available(iOS 17.0, *) {
      if isVideoRotationAngleSupported(o.cameraAngle) { videoRotationAngle = o.cameraAngle }
    } else if isVideoOrientationSupported {
      switch o {
      case .landscapeRight: videoOrientation = .landscapeRight
      case .landscapeLeft: videoOrientation = .landscapeLeft
      case .portraitUpsideDown: videoOrientation = .portraitUpsideDown
      default: videoOrientation = .portrait
      }
    }
  }
}

/// The only camera owner. Recording state lives on `samples`, session setup
/// on `setup`, and detection on `inference`, so none of them blocks another.
final class CaptureService: NSObject, CaptureApi, AVCaptureVideoDataOutputSampleBufferDelegate,
  AVCapturePhotoCaptureDelegate
{
  let session = AVCaptureSession()
  private let setup = DispatchQueue(label: "survey.setup", qos: .userInitiated)
  private let samples = DispatchQueue(label: "survey.samples", qos: .userInteractive)
  private let inference = DispatchQueue(label: "survey.inference", qos: .userInitiated)
  /// Owned by `setup`.
  private var device: AVCaptureDevice?
  private let video = AVCaptureVideoDataOutput()
  private let photo = AVCapturePhotoOutput()
  private let location: LocationService
  private let emit: SurveyEmitter
  private let engine = DetectionEngine.shared
  private var observers: [NSObjectProtocol] = []

  // ---- owned by `samples` ----
  private enum Phase { case idle, ready, starting, recording, pausing, paused, stopping }
  private var phase = Phase.idle
  private var config: CaptureConfig?
  private var trip: String?
  private var journal: JournalWriter?
  private var writer: SegmentWriter?
  private var previous: (id: String, startUtcUs: Int64, continuity: Int)?
  private var ordinal = 0
  private var continuity = 0
  private var sealedUs: Int64 = 0
  private var metres = 0.0
  private var lastFix: CLLocation?
  private var lastTimerUs: Int64 = 0
  private var lastAnchorUs: Int64 = 0
  private var lastSpaceCheckUs: Int64 = 0
  private var dropped = 0
  private var finishing: [Task<Void, Never>] = []
  private var starter: CheckedContinuation<Void, Error>?
  private var snapshotRequest: CheckedContinuation<String, Error>?
  private var photoCount = 0
  private var gps: (id: String, startHostUs: Int64, startUtcUs: Int64)?
  private var gpsTimer: DispatchSourceTimer?

  // ---- owned by `inference`, except the flag read on `samples` ----
  private var detecting = false
  private var thinner = FrameThinner(maxFps: 12)
  private var suspended = false

  private var photoReply: CheckedContinuation<AVCapturePhoto, Error>?

  /// Read by the analysis service, which waits while a trip is recorded.
  private let busyLock = NSLock()
  private var busy = false
  var isRecording: Bool { busyLock.withLock { busy } }
  private func setBusy(_ v: Bool) { busyLock.withLock { busy = v } }

  init(location: LocationService, emit: SurveyEmitter) {
    self.location = location
    self.emit = emit
    super.init()
    location.onFix = { [weak self] l in
      self?.samples.async { self?.receive(l) }
    }
    let nc = NotificationCenter.default
    observers = [
      nc.addObserver(
        forName: .AVCaptureSessionWasInterrupted, object: session, queue: nil
      ) { [weak self] n in self?.interrupted(n) },
      nc.addObserver(
        forName: .AVCaptureSessionInterruptionEnded, object: session, queue: nil
      ) { [weak self] _ in
        self?.samples.async { self?.announce() }
      },
      nc.addObserver(
        forName: .AVCaptureSessionRuntimeError, object: session, queue: nil
      ) { [weak self] _ in self?.runtimeError() },
      nc.addObserver(
        forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main
      ) { [weak self] _ in self?.background() },
      nc.addObserver(
        forName: ProcessInfo.thermalStateDidChangeNotification, object: nil, queue: nil
      ) { [weak self] _ in self?.thermal() },
      nc.addObserver(
        forName: UIDevice.orientationDidChangeNotification, object: nil, queue: .main
      ) { [weak self] _ in
        // The interface turns a moment after the device does.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { self?.turnToInterface() }
      },
    ]
  }

  deinit { observers.forEach(NotificationCenter.default.removeObserver) }

  // MARK: - Set-up

  func configure(rootPath: String) throws {
    try SurveyFiles.configure(rootPath)
    DispatchQueue.global(qos: .utility).async { DetectionEngine.shared.load() }
  }

  func capabilities() async throws -> Capabilities {
    let camera: PermissionState
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized: camera = .granted
    case .notDetermined: camera = .notDetermined
    default: camera = .denied
    }
    return Capabilities(
      camera: camera, location: location.permission, freeBytes: SurveyFiles.freeBytes,
      thermalLevel: Self.thermalLevel, modelReady: engine.ready, modelError: engine.error,
      modelSha256: engine.sha256)
  }

  func requestPermissions(camera: Bool, location wanted: Bool) async throws -> Capabilities {
    if camera, AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
      _ = await AVCaptureDevice.requestAccess(for: .video)
    }
    if wanted { await location.request() }
    return try await capabilities()
  }

  func prepare(config: CaptureConfig) async throws -> Capabilities {
    await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
      inference.async {
        self.engine.load()
        self.thinner = FrameThinner(maxFps: config.maxInferenceFps)
        c.resume()
      }
    }
    if config.recordVideo {
      try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
        setup.async {
          do {
            try self.buildSession(config)
            try self.tuneCamera(fps: config.fps)
            if !self.session.isRunning { self.session.startRunning() }
            c.resume()
          } catch { c.resume(throwing: error) }
        }
      }
      await MainActor.run { self.turnToInterface() }
    }
    if location.permission != .denied { location.start() }
    await MainActor.run {
      UIApplication.shared.isIdleTimerDisabled = true
      UIDevice.current.beginGeneratingDeviceOrientationNotifications()
    }
    await onSamples {
      self.config = config
      self.phase = .ready
      self.announce()
    }
    return try await capabilities()
  }

  private func buildSession(_ c: CaptureConfig) throws {
    session.beginConfiguration()
    defer { session.commitConfiguration() }
    session.sessionPreset = c.height >= 1080 && session.canSetSessionPreset(.hd1920x1080)
      ? .hd1920x1080 : .hd1280x720
    guard session.inputs.isEmpty else { return }
    // The virtual cameras move to the real telephoto and ultra wide lenses by
    // themselves while zooming.
    let kinds: [AVCaptureDevice.DeviceType] = [
      .builtInTripleCamera, .builtInDualWideCamera, .builtInDualCamera, .builtInWideAngleCamera,
    ]
    guard
      let camera = kinds.lazy.compactMap({
        AVCaptureDevice.default($0, for: .video, position: .back)
      }).first
    else { throw SurveyError.make("no_camera", "No rear camera was found.") }
    let input = try AVCaptureDeviceInput(device: camera)
    video.videoSettings = [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
    ]
    // The recording needs every frame. Only detection may skip some.
    video.alwaysDiscardsLateVideoFrames = false
    video.setSampleBufferDelegate(self, queue: samples)
    guard session.canAddInput(input), session.canAddOutput(video), session.canAddOutput(photo)
    else { throw SurveyError.make("camera_busy", "The camera is not available right now.") }
    session.addInput(input)
    session.addOutput(video)
    session.addOutput(photo)
    photo.maxPhotoQualityPrioritization = .quality
    device = camera
  }

  /// Runs after the session is committed, because only then is the camera's
  /// final format known. Every visit starts at the main lens.
  private func tuneCamera(fps: Int64) throws {
    guard let camera = device else { return }
    if let size = camera.activeFormat.supportedMaxPhotoDimensions.last {
      photo.maxPhotoDimensions = size
    }
    try camera.lockForConfiguration()
    let step = CMTime(value: 1, timescale: CMTimeScale(max(1, fps)))
    if camera.activeFormat.videoSupportedFrameRateRanges.contains(where: {
      $0.minFrameRate <= Double(fps) && Double(fps) <= $0.maxFrameRate
    }) {
      camera.activeVideoMinFrameDuration = step
      camera.activeVideoMaxFrameDuration = step
    }
    if camera.isFocusModeSupported(.continuousAutoFocus) { camera.focusMode = .continuousAutoFocus }
    camera.videoZoomFactor = Self.mainLens(camera)
    camera.unlockForConfiguration()
  }

  // MARK: - Zoom

  /// The camera counts from its widest lens. People count from the main one,
  /// so this is the camera's own factor for "1x".
  private static func mainLens(_ d: AVCaptureDevice) -> CGFloat {
    let i = d.constituentDevices.firstIndex { $0.deviceType == .builtInWideAngleCamera } ?? 0
    let starts = d.virtualDeviceSwitchOverVideoZoomFactors
    return i > 0 && i <= starts.count ? CGFloat(starts[i - 1].doubleValue) : 1
  }

  /// More than this only enlarges blur.
  private static let maxZoom: CGFloat = 15

  func zoomRange() async throws -> ZoomRange {
    await withCheckedContinuation { (c: CheckedContinuation<ZoomRange, Never>) in
      setup.async {
        guard let d = self.device else {
          return c.resume(returning: ZoomRange(min: 1, max: 1, lenses: [1]))
        }
        let one = Self.mainLens(d)
        let low = d.minAvailableVideoZoomFactor / one
        let high = min(d.maxAvailableVideoZoomFactor / one, Self.maxZoom)
        let starts = d.virtualDeviceSwitchOverVideoZoomFactors.map { $0.doubleValue / Double(one) }
        c.resume(
          returning: ZoomRange(
            min: Double(low), max: Double(high),
            lenses: ([Double(low)] + starts).filter { $0 <= Double(high) }))
      }
    }
  }

  func setZoom(factor: Double, glide: Bool) throws {
    guard factor.isFinite else { return }
    setup.async {
      guard let d = self.device, (try? d.lockForConfiguration()) != nil else { return }
      defer { d.unlockForConfiguration() }
      let one = Self.mainLens(d)
      let low = d.minAvailableVideoZoomFactor
      let high = min(d.maxAvailableVideoZoomFactor, Self.maxZoom * one)
      let target = min(max(CGFloat(factor) * one, low), high)
      if d.isRampingVideoZoom { d.cancelVideoZoomRamp() }
      if glide {
        // Rate is in doublings per second.
        d.ramp(toVideoZoomFactor: target, withRate: 6)
      } else {
        d.videoZoomFactor = target
      }
    }
  }

  /// Turning the phone gives frames of another shape. The recording then
  /// continues in a new clip, because one clip has one shape.
  @MainActor private func turnToInterface() {
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    guard let o = scene?.interfaceOrientation, o != .unknown else { return }
    setup.async {
      self.video.connection(with: .video)?.turn(to: o)
      self.photo.connection(with: .video)?.turn(to: o)
    }
  }

  // MARK: - Recording

  func start(tripId: String, title: String) async throws {
    try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
      samples.async {
        guard self.phase == .ready, let config = self.config else {
          return c.resume(throwing: SurveyError.make("not_ready", "The recorder is not ready."))
        }
        do {
          let j = try JournalWriter(url: SurveyFiles.url("trips/\(tripId)/journal.jsonl"))
          j.add(
            "tripStart",
            [
              "trip": tripId, "mode": config.recordVideo ? "video" : "gps", "title": title,
              "utcUs": SurveyClock.utcUs,
            ], sync: true)
          self.journal = j
        } catch {
          return c.resume(throwing: error)
        }
        self.trip = tripId
        self.ordinal = 0
        self.continuity = 0
        self.sealedUs = 0
        self.metres = 0
        self.lastFix = nil
        self.previous = nil
        self.dropped = 0
        self.photoCount = 0
        self.starter = c
        self.phase = .starting
        self.setBusy(true)
        if config.recordVideo {
          // Completed by the first written frame.
          self.failStart(after: 8, "The camera did not deliver any video.")
        } else if let l = self.location.last, -l.timestamp.timeIntervalSinceNow < 5 {
          self.beginGps()
        } else {
          // Completed by the first accepted position.
          self.failStart(after: 20, "There is no GPS signal yet. Try again outside.")
        }
      }
    }
  }

  private func failStart(after s: Double, _ message: String) {
    let id = trip
    samples.asyncAfter(deadline: .now() + s) {
      guard self.phase == .starting, self.trip == id, let c = self.starter else { return }
      self.starter = nil
      self.writer = nil
      self.journal?.close()
      self.journal = nil
      // Nothing was recorded, so the empty folder goes too.
      if let id, let u = try? SurveyFiles.url("trips/\(id)") {
        try? FileManager.default.removeItem(at: u)
      }
      self.trip = nil
      self.phase = .ready
      self.setBusy(false)
      c.resume(throwing: SurveyError.make("start_timeout", message))
    }
  }

  private func began() {
    phase = .recording
    announce()
    starter?.resume()
    starter = nil
  }

  func pause() async throws { await seal(as: .paused, kind: "pause") }

  func resume() async throws {
    await onSamples {
      guard self.phase == .paused else { return }
      self.continuity += 1
      self.lastFix = nil
      if self.config?.recordVideo == true {
        // The next frame opens a clip.
        self.phase = .recording
        self.announce()
      } else {
        self.beginGps()
      }
    }
  }

  func stop() async throws {
    let active: Bool = await onSamples { self.trip != nil && self.phase != .stopping }
    guard active else { return }
    await seal(as: .stopping, kind: nil)
    await onSamples {
      self.journal?.add("tripEnd", ["utcUs": SurveyClock.utcUs], sync: true)
      self.journal?.close()
      self.journal = nil
      self.trip = nil
      self.phase = .ready
      self.setBusy(false)
      self.emit.state(.idle, trip: nil)
    }
  }

  func close() async throws {
    try await stop()
    location.stop()
    await onSamples { self.phase = .idle }
    await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
      setup.async {
        if self.session.isRunning { self.session.stopRunning() }
        c.resume()
      }
    }
    await MainActor.run {
      UIApplication.shared.isIdleTimerDisabled = false
      UIDevice.current.endGeneratingDeviceOrientationNotifications()
    }
  }

  private func onSamples<T>(_ f: @escaping () -> T) async -> T {
    await withCheckedContinuation { c in samples.async { c.resume(returning: f()) } }
  }

  /// Closes the open segment and waits until its file is complete.
  private func seal(as next: Phase, kind: String?) async {
    let work: [Task<Void, Never>] = await onSamples {
      guard self.phase == .recording || self.phase == .paused || self.phase == .starting else {
        return self.finishing
      }
      let was = self.phase
      self.phase = next == .paused ? .pausing : next
      if was == .starting {
        self.starter?.resume(
          throwing: SurveyError.make("cancelled", "The recording was stopped."))
        self.starter = nil
      }
      if let kind, let seg = self.writer?.id ?? self.gps?.id {
        self.journal?.add(kind, ["seg": seg, "us": self.openUs], sync: true)
      }
      self.closeWriter(at: nil)
      self.closeGps()
      self.snapshotRequest?.resume(
        throwing: SurveyError.make("not_recording", "Resume the recording first."))
      self.snapshotRequest = nil
      return self.finishing
    }
    for t in work { await t.value }
    await onSamples {
      self.finishing.removeAll()
      if self.phase == .pausing { self.phase = .paused }
      self.announce()
    }
  }

  private var openUs: Int64 {
    if let w = writer { return w.localUs(w.last) }
    if let g = gps { return SurveyClock.hostUs - g.startHostUs }
    return 0
  }

  private func announce() {
    switch phase {
    case .idle: emit.state(.idle, trip: nil)
    case .ready: emit.state(.ready, trip: nil)
    case .starting: emit.state(.preparing, trip: trip)
    case .recording: emit.state(.recording, trip: trip, segment: writer?.id ?? gps?.id)
    case .pausing, .paused: emit.state(.paused, trip: trip)
    case .stopping: emit.state(.finalizing, trip: trip)
    }
  }

  private func openWriter(
    _ sample: CMSampleBuffer, _ pixels: CVPixelBuffer, _ pts: CMTime
  ) throws {
    guard let trip else { return }
    let sync = session.synchronizationClock ?? CMClockGetHostTimeClock()
    let host = SurveyClock.us(CMSyncConvertTime(pts, from: sync, to: CMClockGetHostTimeClock()))
    let w = try SegmentWriter(
      trip: trip, ordinal: ordinal, continuity: continuity, sample: sample, pixels: pixels,
      pts: pts, hostUs: host)
    ordinal += 1
    writer = w
    lastAnchorUs = 0
    journal?.add(
      "segStart",
      [
        "seg": w.id, "path": w.relativePath, "hostUs": host, "utcUs": w.startUtcUs,
        "cont": continuity, "width": w.width, "height": w.height, "rotation": 0,
        "ptsValue": pts.value, "timescale": Int64(pts.timescale),
      ], sync: true)
  }

  /// `end` is the first frame of the following clip, so no time is lost.
  private func closeWriter(at end: CMTime?) {
    guard let w = writer else { return }
    writer = nil
    previous = (w.id, w.startUtcUs, w.continuity)
    sealedUs += w.localUs(end ?? CMTimeAdd(w.last, CMTime(value: 1, timescale: 30)))
    if dropped > 0 {
      journal?.add("dropped", ["seg": w.id, "us": w.localUs(w.last), "count": dropped])
      dropped = 0
    }
    let j = journal
    // Keeps the app alive long enough to finish the file.
    let saved = DispatchSemaphore(value: 0)
    ProcessInfo.processInfo.performExpiringActivity(withReason: "Finish clip") { expired in
      if !expired { _ = saved.wait(timeout: .now() + 20) }
    }
    finishing.append(
      Task {
        let us = await w.finish(at: end)
        j?.add("segEnd", ["seg": w.id, "durUs": us], sync: true)
        saved.signal()
      })
  }

  // MARK: - Camera frames

  func captureOutput(
    _ output: AVCaptureOutput, didOutput sample: CMSampleBuffer, from connection: AVCaptureConnection
  ) {
    guard let pixels = CMSampleBufferGetImageBuffer(sample) else { return }
    let pts = CMSampleBufferGetPresentationTimeStamp(sample)
    if phase == .starting || phase == .recording { write(sample, pixels, pts) }
    if snapshotRequest != nil, let w = writer { saveSnapshot(pixels, w, pts) }
    detect(pixels, pts)
  }

  func captureOutput(
    _ output: AVCaptureOutput, didDrop sample: CMSampleBuffer, from connection: AVCaptureConnection
  ) {
    if phase == .recording { dropped += 1 }
  }

  private func write(_ sample: CMSampleBuffer, _ pixels: CVPixelBuffer, _ pts: CMTime) {
    do {
      if let w = writer {
        let shape =
          w.width != CVPixelBufferGetWidth(pixels) || w.height != CVPixelBufferGetHeight(pixels)
        let full = w.localUs(pts) >= (config?.segmentSeconds ?? 60) * 1_000_000
        if w.failed { throw SurveyError.make("writer_failure", "The video file was damaged.") }
        if shape || full { closeWriter(at: pts) }
      }
      if writer == nil { try openWriter(sample, pixels, pts) }
      guard let w = writer else { return }
      if w.append(sample, pts: pts) {
        if phase == .starting { began() }
      } else {
        dropped += 1
      }
      tick(w.id, sealedUs + w.localUs(pts))
    } catch {
      // Sealed clips stay valid. The person is told and can stop safely.
      emit.error("writer_failure", "Video could not be saved. The trip was paused.")
      Task { await self.seal(as: .paused, kind: "interrupt") }
    }
  }

  /// Runs a few times a second for the clock, anchors and free space.
  private func tick(_ seg: String, _ total: Int64) {
    if abs(total - lastTimerUs) >= 250_000 {
      lastTimerUs = total
      emit.timer(total, metres)
    }
    let host = SurveyClock.hostUs
    if host - lastAnchorUs > 10_000_000 {
      lastAnchorUs = host
      journal?.add("anchor", ["seg": seg, "hostUs": host, "utcUs": SurveyClock.utcUs])
    }
    if host - lastSpaceCheckUs > 5_000_000 {
      lastSpaceCheckUs = host
      if SurveyFiles.freeBytes < 150_000_000 {
        emit.error("storage_low", "Storage is almost full. The trip was paused.", retryable: false)
        Task { await self.seal(as: .paused, kind: "interrupt") }
      }
    }
  }

  private func detect(_ pixels: CVPixelBuffer, _ pts: CMTime) {
    guard config?.liveDetection == true, !suspended, !detecting, engine.ready,
      thinner.accepts(SurveyClock.us(pts)), let c = config
    else { return }
    detecting = true
    let segment = phase == .recording ? writer : nil
    let shape = Double(CVPixelBufferGetWidth(pixels)) / Double(CVPixelBufferGetHeight(pixels))
    inference.async {
      let boxes = try? self.engine.detect(
        CIImage(cvPixelBuffer: pixels), cutoff: c.inferenceCutoff, iou: c.iouThreshold)
      self.samples.async {
        self.detecting = false
        guard let boxes else { return }
        let us = segment?.localUs(pts) ?? 0
        let frame = NativeFrame(
          segmentId: segment?.id ?? "preview", localUs: us, durationUs: 1_000_000 / max(1, c.fps),
          boxes: boxes)
        self.emit.preview(frame, aspect: shape)
        if let segment { self.journal?.add("frame", frame.record(segment: segment.id)) }
      }
    }
  }

  // MARK: - Location

  private func receive(_ l: CLLocation) {
    emit.fix(l.native)
    if phase == .starting, config?.recordVideo == false {
      beginGps()
    }
    guard phase == .recording, let journal else { return }
    let utc = SurveyClock.us(l.timestamp)
    var target: String?
    if let w = writer {
      // A sample measured just before the clip changed belongs to the old one.
      target =
        utc < w.startUtcUs && previous?.continuity == w.continuity ? previous?.id : w.id
    } else {
      target = gps?.id
    }
    guard let target else { return }
    journal.add("fix", l.record(segment: target))
    guard l.horizontalAccuracy <= 30 else { return }
    if let p = lastFix, l.timestamp.timeIntervalSince(p.timestamp) <= 3 {
      metres += l.distance(from: p)
    }
    lastFix = l
  }

  /// A GPS survey uses the same clocks without a camera.
  private func beginGps() {
    guard let trip else { return }
    let id = "\(trip)-s\(ordinal)"
    let host = SurveyClock.hostUs, utc = SurveyClock.utcUs
    ordinal += 1
    gps = (id, host, utc)
    lastAnchorUs = 0
    journal?.add(
      "segStart", ["seg": id, "hostUs": host, "utcUs": utc, "cont": continuity], sync: true)
    let t = DispatchSource.makeTimerSource(queue: samples)
    t.schedule(deadline: .now(), repeating: .milliseconds(250))
    t.setEventHandler { [weak self] in
      guard let self, let g = self.gps else { return }
      self.tick(g.id, self.sealedUs + SurveyClock.hostUs - g.startHostUs)
    }
    gpsTimer = t
    t.resume()
    began()
  }

  private func closeGps() {
    guard let g = gps else { return }
    gpsTimer?.cancel()
    gpsTimer = nil
    let us = SurveyClock.hostUs - g.startHostUs
    sealedUs += us
    journal?.add("segEnd", ["seg": g.id, "durUs": us], sync: true)
    gps = nil
  }

  // MARK: - Photos and notes

  func snapshot() async throws -> String {
    try await withCheckedThrowingContinuation { (c: CheckedContinuation<String, Error>) in
      samples.async {
        guard self.phase == .recording, self.writer != nil, self.snapshotRequest == nil else {
          return c.resume(
            throwing: SurveyError.make("not_recording", "Resume the recording first."))
        }
        self.snapshotRequest = c
      }
    }
  }

  private func saveSnapshot(_ pixels: CVPixelBuffer, _ w: SegmentWriter, _ pts: CMTime) {
    guard let c = snapshotRequest, let trip else { return }
    snapshotRequest = nil
    photoCount += 1
    let rel = "trips/\(trip)/photo-\(photoCount).jpg"
    let us = w.localUs(pts), seg = w.id, j = journal
    inference.async {
      do {
        guard let data = self.engine.jpeg(CIImage(cvPixelBuffer: pixels)) else {
          throw SurveyError.make("photo_failed", "The photo could not be saved.")
        }
        try data.write(to: SurveyFiles.url(rel), options: .atomic)
        j?.add("snapshot", ["seg": seg, "us": us, "path": rel], sync: true)
        c.resume(returning: rel)
      } catch { c.resume(throwing: error) }
    }
  }

  func addNote(kind: String, text: String) throws {
    samples.async {
      guard let trip = self.trip, let seg = self.writer?.id ?? self.gps?.id else { return }
      let us = self.openUs
      guard kind == "photo" else {
        var d: [String: Any] = ["seg": seg, "us": us, "text": text]
        if let l = self.lastFix {
          d["lat"] = l.coordinate.latitude
          d["lon"] = l.coordinate.longitude
        }
        self.journal?.add(kind == "waypoint" ? "waypoint" : "note", d, sync: true)
        return
      }
      self.photoCount += 1
      let rel = "trips/\(trip)/photo-\(self.photoCount).jpg"
      do {
        try FileManager.default.copyItem(at: URL(fileURLWithPath: text), to: SurveyFiles.url(rel))
        self.journal?.add("snapshot", ["seg": seg, "us": us, "path": rel], sync: true)
      } catch {
        self.emit.error("photo_failed", "The photo could not be saved.")
      }
    }
  }

  func takePhoto(tripId: String) async throws -> PhotoResult {
    let shot = try await withCheckedThrowingContinuation {
      (c: CheckedContinuation<AVCapturePhoto, Error>) in
      setup.async {
        guard self.session.isRunning, self.photoReply == nil else {
          return c.resume(throwing: SurveyError.make("not_ready", "The camera is not ready."))
        }
        self.photoReply = c
        let s = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
        s.maxPhotoDimensions = self.photo.maxPhotoDimensions
        s.photoQualityPrioritization = .quality
        self.photo.capturePhoto(with: s, delegate: self)
      }
    }
    guard let data = shot.fileDataRepresentation() else {
      throw SurveyError.make("photo_failed", "The photo could not be saved.")
    }
    let fix = location.last.flatMap { abs($0.timestamp.timeIntervalSinceNow) <= 10 ? $0 : nil }
    return try await store(data, trip: tripId, title: "Smart photo", utcUs: SurveyClock.utcUs, fix: fix)
  }

  func photoOutput(
    _ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?
  ) {
    setup.async {
      let c = self.photoReply
      self.photoReply = nil
      if let error { c?.resume(throwing: error) } else { c?.resume(returning: photo) }
    }
  }

  func importPhoto(tripId: String, sourcePath: String) async throws -> PhotoResult {
    let data = try Data(contentsOf: URL(fileURLWithPath: sourcePath))
    let meta = PhotoMetadata(data)
    return try await store(
      data, trip: tripId, title: "Imported photo", utcUs: meta.utcUs, fix: nil, meta: meta)
  }

  /// Writes a one-frame trip through the same journal as everything else.
  private func store(
    _ data: Data, trip: String, title: String, utcUs: Int64?, fix: CLLocation?,
    meta: PhotoMetadata? = nil
  ) async throws -> PhotoResult {
    guard let raw = CIImage(data: data, options: [.applyOrientationProperty: true]) else {
      throw SurveyError.make("bad_photo", "This picture cannot be read.")
    }
    let rel = "trips/\(trip)/photo.jpg", seg = "\(trip)-s0"
    let j = try JournalWriter(url: SurveyFiles.url("trips/\(trip)/journal.jsonl"))
    defer { j.close() }
    // JPEG and HEIC originals are kept byte for byte.
    try data.write(to: SurveyFiles.url(rel), options: .atomic)
    let w = Int(raw.extent.width), h = Int(raw.extent.height)
    let boxes: [NativeBox]? = await withCheckedContinuation { c in
      inference.async {
        self.engine.load()
        c.resume(returning: try? self.engine.detect(raw, cutoff: 0.25, iou: 0.45))
      }
    }
    let now = SurveyClock.utcUs
    let utc = utcUs ?? now
    j.add("tripStart", ["trip": trip, "mode": "photo", "title": title, "utcUs": utc])
    j.add(
      "segStart",
      [
        "seg": seg, "path": rel, "hostUs": SurveyClock.hostUs, "utcUs": utc, "cont": 0,
        "width": w, "height": h, "rotation": 0,
      ])
    if utcUs == nil { j.add("timeUnknown", ["seg": seg, "us": 0]) }
    if let fix { j.add("fix", fix.record(segment: seg)) }
    if let lat = meta?.lat, let lon = meta?.lon {
      j.add("placed", ["seg": seg, "us": 0, "lat": lat, "lon": lon, "source": "exif"])
    }
    if let boxes {
      let f = NativeFrame(segmentId: seg, localUs: 0, durationUs: 1, boxes: boxes)
      j.add("frame", f.record(segment: seg))
    }
    j.add("segEnd", ["seg": seg, "durUs": 1])
    j.add("tripEnd", ["utcUs": now], sync: true)
    return PhotoResult(
      relativePath: rel, width: Int64(w), height: Int64(h), boxes: boxes ?? [],
      captureUtcUs: utcUs, fix: fix?.native, exifLat: meta?.lat, exifLon: meta?.lon)
  }

  // MARK: - Interruptions

  private func interrupted(_ n: Notification) {
    Task {
      let recording: Bool = await self.onSamples { self.phase == .recording }
      guard recording else { return }
      await self.seal(as: .paused, kind: "interrupt")
      self.emit.error(
        "interrupted", "The camera was interrupted. Tap play to continue the trip.")
    }
  }

  private func background() {
    // The camera stops in the background, so a survey stops there too rather
    // than leaving an unexplained gap.
    Task { await self.seal(as: .paused, kind: "interrupt") }
  }

  private func runtimeError() {
    Task {
      await self.seal(as: .paused, kind: "interrupt")
      self.setup.async { if !self.session.isRunning { self.session.startRunning() } }
      self.emit.error("camera_error", "The camera restarted. Tap play to continue the trip.")
    }
  }

  private static var thermalLevel: Int64 {
    switch ProcessInfo.processInfo.thermalState {
    case .nominal: return 0
    case .fair: return 1
    case .serious: return 2
    case .critical: return 3
    @unknown default: return 0
    }
  }

  /// Recording always wins over live detection when the phone gets hot.
  private func thermal() {
    let level = Self.thermalLevel
    samples.async {
      let fps = self.config?.maxInferenceFps ?? 12
      self.suspended = level >= 3
      self.thinner = FrameThinner(maxFps: level == 2 ? max(1, fps / 3) : fps)
      if let seg = self.writer?.id {
        self.journal?.add("thermal", ["seg": seg, "us": self.openUs, "level": level])
      }
      self.emit.thermal(level, suspended: self.suspended)
    }
  }

  func probeMedia(relativePath: String) async throws -> Int64? {
    let url = try SurveyFiles.url(relativePath)
    if relativePath.hasSuffix(".jpg") {
      return CGImageSourceCreateWithURL(url as CFURL, nil).map(CGImageSourceGetCount) ?? 0 > 0
        ? 1 : nil
    }
    let asset = AVURLAsset(url: url, options: [AVURLAssetPreferPreciseDurationAndTimingKey: true])
    guard let (playable, duration) = try? await asset.load(.isPlayable, .duration), playable,
      duration.isNumeric, duration.value > 0
    else { return nil }
    return SurveyClock.us(duration)
  }
}

extension NativeFrame {
  /// Compact form read by the Dart importer.
  func record(segment: String) -> [String: Any] {
    [
      "seg": segment, "us": localUs, "dur": durationUs,
      "d": boxes.map { b -> [Any] in
        [
          b.classId, r(b.confidence), r(b.x), r(b.y), r(b.w), r(b.h),
        ]
      },
    ]
  }
  private func r(_ v: Double) -> Double { (v * 100_000).rounded() / 100_000 }
}

/// Original time and place of an imported picture. Anything missing stays nil.
struct PhotoMetadata {
  var utcUs: Int64?
  var lat: Double?
  var lon: Double?

  init(_ data: Data) {
    guard let s = CGImageSourceCreateWithData(data as CFData, nil),
      let p = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as? [CFString: Any]
    else { return }
    if let e = p[kCGImagePropertyExifDictionary] as? [CFString: Any],
      let t = e[kCGImagePropertyExifDateTimeOriginal] as? String,
      // Without a zone the moment is ambiguous and is not guessed.
      let zone = e[kCGImagePropertyExifOffsetTimeOriginal] as? String
    {
      let f = DateFormatter()
      f.locale = Locale(identifier: "en_US_POSIX")
      f.dateFormat = "yyyy:MM:dd HH:mm:ssxxx"
      utcUs = f.date(from: t + zone).map(SurveyClock.us)
    }
    if let g = p[kCGImagePropertyGPSDictionary] as? [CFString: Any],
      let la = g[kCGImagePropertyGPSLatitude] as? Double,
      let lo = g[kCGImagePropertyGPSLongitude] as? Double
    {
      lat = (g[kCGImagePropertyGPSLatitudeRef] as? String) == "S" ? -la : la
      lon = (g[kCGImagePropertyGPSLongitudeRef] as? String) == "W" ? -lo : lo
    }
  }
}
