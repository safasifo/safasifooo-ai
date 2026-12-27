import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../domain/models.dart';
import 'survey_api.g.dart';

export 'survey_api.g.dart'
    show
        CaptureConfig,
        Capabilities,
        NativeBox,
        NativeFix,
        NativeFrame,
        NativeState,
        PermissionState,
        PhotoResult,
        ThumbRequest,
        ZoomRange,
        NativeClip;

sealed class SurveyEvent {
  const SurveyEvent();
}

class StateEvent extends SurveyEvent {
  const StateEvent(this.state, this.tripId);
  final NativeState state;
  final String? tripId;
}

class FixEvent extends SurveyEvent {
  const FixEvent(this.fix);
  final NativeFix fix;
}

class PreviewEvent extends SurveyEvent {
  const PreviewEvent(this.boxes, this.aspect);
  final List<Detection> boxes;
  final double aspect;
}

class TimerEvent extends SurveyEvent {
  const TimerEvent(this.recordedUs, this.distanceM);
  final int recordedUs;
  final double distanceM;
}

class ThermalEvent extends SurveyEvent {
  const ThermalEvent(this.level, this.detectionSuspended);
  final int level;
  final bool detectionSuspended;
}

class ErrorEvent extends SurveyEvent {
  const ErrorEvent(this.code, this.message, this.retryable);
  final String code;
  final String message;
  final bool retryable;
}

class AnalysisBatchEvent extends SurveyEvent {
  const AnalysisBatchEvent(this.tripId, this.frames, this.progress);
  final String tripId;
  final List<NativeFrame> frames;
  final double progress;
}

class AnalysisDoneEvent extends SurveyEvent {
  const AnalysisDoneEvent(this.tripId, this.complete);
  final String tripId;
  final bool complete;
}

/// Everything the app needs from the phone. Features depend on this type and
/// never on the generated bridge.
abstract class SurveyService {
  bool get isSupported;

  /// True when the camera feed is a bundled clip rather than a real camera.
  bool get isSample;
  Stream<SurveyEvent> get events;
  Future<void> configure(String rootPath);
  Future<Capabilities> capabilities();
  Future<Capabilities> requestPermissions({
    required bool camera,
    required bool location,
  });
  Future<Capabilities> prepare(CaptureConfig config);
  Future<ZoomRange> zoomRange();
  Future<void> setZoom(double factor, {bool glide = false});
  Future<void> start(String tripId, String title);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> snapshot();
  Future<PhotoResult> takePhoto(String tripId);
  Future<PhotoResult> importPhoto(String tripId, String sourcePath);
  Future<void> addNote(String kind, String text);
  Future<void> close();
  Future<int?> probeMedia(String relativePath);
  Future<void> analyse(
    String tripId,
    List<NativeClip> clips, {
    required double cutoff,
    required double iou,
    required int maxFps,
  });
  Future<void> cancelAnalysis(String tripId);
  Future<List<String>> makeThumbnails(List<ThumbRequest> requests);
  Widget buildPreview(BuildContext context);
}

Detection _box(NativeBox b, String seg, int us, int i) => Detection(
  id: '$us-$i',
  segmentId: seg,
  localUs: us,
  cls: AssetClass.fromCoco(b.classId)!,
  confidence: b.confidence,
  box: BBox(b.x, b.y, b.w, b.h),
);

/// iPhone implementation backed by the Swift pipeline.
class NativeSurveyService extends SurveyService implements SurveyEvents {
  NativeSurveyService() {
    SurveyEvents.setUp(this);
  }
  final _capture = CaptureApi();
  final _analysis = AnalysisApi();
  final _events = StreamController<SurveyEvent>.broadcast();

  @override
  bool get isSupported => true;
  @override
  bool get isSample => false;
  @override
  Stream<SurveyEvent> get events => _events.stream;

  @override
  Future<void> configure(String rootPath) => _capture.configure(rootPath);
  @override
  Future<Capabilities> capabilities() => _capture.capabilities();
  @override
  Future<Capabilities> requestPermissions({
    required bool camera,
    required bool location,
  }) => _capture.requestPermissions(camera, location);
  @override
  Future<Capabilities> prepare(CaptureConfig config) =>
      _capture.prepare(config);
  @override
  Future<ZoomRange> zoomRange() => _capture.zoomRange();
  @override
  Future<void> setZoom(double factor, {bool glide = false}) =>
      _capture.setZoom(factor, glide);
  @override
  Future<void> start(String tripId, String title) =>
      _capture.start(tripId, title);
  @override
  Future<void> pause() => _capture.pause();
  @override
  Future<void> resume() => _capture.resume();
  @override
  Future<void> stop() => _capture.stop();
  @override
  Future<void> snapshot() => _capture.snapshot();
  @override
  Future<PhotoResult> takePhoto(String tripId) => _capture.takePhoto(tripId);
  @override
  Future<PhotoResult> importPhoto(String tripId, String sourcePath) =>
      _capture.importPhoto(tripId, sourcePath);
  @override
  Future<void> addNote(String kind, String text) =>
      _capture.addNote(kind, text);
  @override
  Future<void> close() => _capture.close();
  @override
  Future<int?> probeMedia(String relativePath) =>
      _capture.probeMedia(relativePath);
  @override
  Future<void> analyse(
    String tripId,
    List<NativeClip> clips, {
    required double cutoff,
    required double iou,
    required int maxFps,
  }) => _analysis.analyse(tripId, clips, cutoff, iou, maxFps, 0, 0);
  @override
  Future<void> cancelAnalysis(String tripId) => _analysis.cancel(tripId);
  @override
  Future<List<String>> makeThumbnails(List<ThumbRequest> requests) =>
      _analysis.makeThumbnails(requests);

  @override
  Widget buildPreview(BuildContext context) => const UiKitView(
    viewType: 'safasifooo/preview',
    creationParamsCodec: StandardMessageCodec(),
  );

  // ---- callbacks from Swift ---------------------------------------------

  @override
  void onState(NativeState state, String? tripId, String? segmentId) =>
      _events.add(StateEvent(state, tripId));
  @override
  void onFix(NativeFix fix) => _events.add(FixEvent(fix));
  @override
  void onPreviewFrame(NativeFrame frame, double aspect) => _events.add(
    PreviewEvent([
      for (final (i, b) in frame.boxes.indexed)
        if (AssetClass.fromCoco(b.classId) != null)
          _box(b, frame.segmentId, frame.localUs, i),
    ], aspect),
  );
  @override
  void onTimer(int recordedUs, double distanceM) =>
      _events.add(TimerEvent(recordedUs, distanceM));
  @override
  void onThermal(int level, bool detectionSuspended) =>
      _events.add(ThermalEvent(level, detectionSuspended));
  @override
  void onError(String code, String message, bool retryable) =>
      _events.add(ErrorEvent(code, message, retryable));
  @override
  void onAnalysisFrames(
    String tripId,
    List<NativeFrame> frames,
    double progress,
  ) => _events.add(AnalysisBatchEvent(tripId, frames, progress));
  @override
  void onAnalysisDone(String tripId, bool complete) =>
      _events.add(AnalysisDoneEvent(tripId, complete));
}

/// Used where no camera pipeline exists yet (Android, browser, tests).
class UnsupportedSurveyService extends SurveyService {
  static Never _no() => throw PlatformException(
    code: 'unsupported',
    message: 'Recording needs an iPhone.',
  );
  @override
  bool get isSupported => false;
  @override
  bool get isSample => false;
  @override
  Stream<SurveyEvent> get events => const Stream.empty();
  @override
  Future<void> configure(String rootPath) async {}
  @override
  Future<Capabilities> capabilities() async => _none;
  @override
  Future<Capabilities> requestPermissions({
    required bool camera,
    required bool location,
  }) async => _none;
  static final _none = Capabilities(
    camera: PermissionState.denied,
    location: PermissionState.denied,
    freeBytes: 0,
    thermalLevel: 0,
    modelReady: false,
  );
  @override
  Future<Capabilities> prepare(CaptureConfig config) async => _no();
  @override
  Future<ZoomRange> zoomRange() async =>
      ZoomRange(min: 1, max: 1, lenses: const [1]);
  @override
  Future<void> setZoom(double factor, {bool glide = false}) async {}
  @override
  Future<void> start(String tripId, String title) async => _no();
  @override
  Future<void> pause() async => _no();
  @override
  Future<void> resume() async => _no();
  @override
  Future<void> stop() async {}
  @override
  Future<void> snapshot() async => _no();
  @override
  Future<PhotoResult> takePhoto(String tripId) async => _no();
  @override
  Future<PhotoResult> importPhoto(String tripId, String sourcePath) async =>
      _no();
  @override
  Future<void> addNote(String kind, String text) async => _no();
  @override
  Future<void> close() async {}
  @override
  Future<int?> probeMedia(String relativePath) async => null;
  @override
  Future<void> analyse(
    String tripId,
    List<NativeClip> clips, {
    required double cutoff,
    required double iou,
    required int maxFps,
  }) async => _no();
  @override
  Future<void> cancelAnalysis(String tripId) async {}
  @override
  Future<List<String>> makeThumbnails(List<ThumbRequest> requests) async =>
      const [];
  @override
  Widget buildPreview(BuildContext context) => const SizedBox.shrink();
}

SurveyService createSurveyService() =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
    ? NativeSurveyService()
    : UnsupportedSurveyService();
