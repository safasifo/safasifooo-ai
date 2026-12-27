import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../../app/settings.dart';
import '../../domain/models.dart';
import '../../platform/survey_service.dart';

enum CaptureBlock {
  none,
  unsupported,
  camera,
  location,
  model,
  storage,
  failed,
}

/// What the recording screen shows. The phone reports state; this never
/// claims to be recording before the first frame or fix has been written.
@immutable
class RecordingState {
  const RecordingState({
    this.phase = NativeState.preparing,
    this.block = CaptureBlock.none,
    this.fix,
    this.fixAt,
    this.recordedUs = 0,
    this.distanceM = 0,
    this.boxes = const [],
    this.aspect = 9 / 16,
    this.detectionSuspended = false,
    this.locationAllowed = true,
    this.reducedPrecision = false,
    this.zoom = 1,
    this.zoomRange,
    this.message,
  });
  final NativeState phase;
  final CaptureBlock block;
  final NativeFix? fix;
  final DateTime? fixAt;
  final int recordedUs;
  final double distanceM;
  final List<Detection> boxes;
  final double aspect;
  final bool detectionSuspended;
  final bool locationAllowed;
  final bool reducedPrecision;
  final double zoom;

  /// Null until the camera is ready.
  final ZoomRange? zoomRange;
  final String? message;

  bool get active =>
      phase == NativeState.recording || phase == NativeState.paused;

  RecordingState copyWith({
    NativeState? phase,
    CaptureBlock? block,
    NativeFix? fix,
    DateTime? fixAt,
    int? recordedUs,
    double? distanceM,
    List<Detection>? boxes,
    double? aspect,
    bool? detectionSuspended,
    bool? locationAllowed,
    bool? reducedPrecision,
    double? zoom,
    ZoomRange? zoomRange,
    String? message,
  }) => RecordingState(
    phase: phase ?? this.phase,
    block: block ?? this.block,
    fix: fix ?? this.fix,
    fixAt: fixAt ?? this.fixAt,
    recordedUs: recordedUs ?? this.recordedUs,
    distanceM: distanceM ?? this.distanceM,
    boxes: boxes ?? this.boxes,
    aspect: aspect ?? this.aspect,
    detectionSuspended: detectionSuspended ?? this.detectionSuspended,
    locationAllowed: locationAllowed ?? this.locationAllowed,
    reducedPrecision: reducedPrecision ?? this.reducedPrecision,
    zoom: zoom ?? this.zoom,
    zoomRange: zoomRange ?? this.zoomRange,
    message: message,
  );
}

class RecordingController extends ValueNotifier<RecordingState> {
  RecordingController(this.service, this.settings, {required this.gpsOnly})
    : super(const RecordingState()) {
    _sub = service.events.listen(_onEvent);
  }
  final SurveyService service;
  final AppSettings settings;
  final bool gpsOnly;
  final String tripId = const Uuid().v4();
  late final StreamSubscription<SurveyEvent> _sub;
  bool _closed = false;
  bool _started = false;
  bool _busy = false;

  /// About 100 MB covers a minute of video plus room to finish the file.
  static const _minFreeBytes = 300 * 1000 * 1000;

  void _set(RecordingState s) {
    if (!_closed) value = s;
  }

  Future<void> prepare({bool withoutLocation = false}) async {
    if (!service.isSupported) {
      _set(value.copyWith(block: CaptureBlock.unsupported));
      return;
    }
    _set(const RecordingState());
    try {
      final c = await service.requestPermissions(
        camera: !gpsOnly,
        location: true,
      );
      final located =
          c.location == PermissionState.granted ||
          c.location == PermissionState.reduced;
      if (!gpsOnly && c.camera != PermissionState.granted) {
        return _set(value.copyWith(block: CaptureBlock.camera));
      }
      if (!located && (gpsOnly || !withoutLocation)) {
        return _set(value.copyWith(block: CaptureBlock.location));
      }
      if (c.freeBytes < _minFreeBytes) {
        return _set(value.copyWith(block: CaptureBlock.storage));
      }
      final p = await service.prepare(
        CaptureConfig(
          height: settings.fullHd ? 1080 : 720,
          fps: 30,
          segmentSeconds: settings.segmentSeconds,
          maxInferenceFps: settings.maxInferenceFps,
          inferenceCutoff: AppSettings.inferenceCutoff,
          iouThreshold: .45,
          liveDetection: settings.liveDetection && !gpsOnly,
          recordVideo: !gpsOnly,
        ),
      );
      final zoom = gpsOnly ? null : await service.zoomRange();
      _set(
        value.copyWith(
          zoomRange: zoom,
          phase: value.phase == NativeState.preparing
              ? NativeState.ready
              : value.phase,
          locationAllowed: located,
          reducedPrecision: c.location == PermissionState.reduced,
          message: !gpsOnly && !p.modelReady
              ? 'Objects cannot be detected live. Video and GPS still record.'
              : null,
        ),
      );
    } catch (e) {
      _set(value.copyWith(block: CaptureBlock.failed, message: _text(e)));
    }
  }

  static String _text(Object e) => e is PlatformException
      ? (e.message ?? 'The recorder stopped working.')
      : 'The recorder stopped working.';

  Future<void> _guard(Future<void> Function() f) async {
    if (_busy || _closed) return;
    _busy = true;
    try {
      await f();
    } catch (e) {
      _set(value.copyWith(message: _text(e)));
    } finally {
      _busy = false;
    }
  }

  Future<void> start(String title) => _guard(() async {
    await service.start(tripId, title);
    _started = true;
  });
  Future<void> togglePause() => _guard(
    () =>
        value.phase == NativeState.paused ? service.resume() : service.pause(),
  );
  Future<void> snapshot() => _guard(() async {
    await service.snapshot();
    unawaited(HapticFeedback.mediumImpact());
    _set(
      value.copyWith(
        message: service.isSample
            ? 'Photos are not saved in the sample'
            : 'Photo saved to this trip',
      ),
    );
  });
  Future<void> note(String kind, String text) => _guard(() async {
    await service.addNote(kind, text);
    _set(
      value.copyWith(
        message: switch (kind) {
          'waypoint' => 'Waypoint saved',
          'photo' => 'Photo added',
          _ => 'Note saved',
        },
      ),
    );
  });

  double? _zoomNext;
  bool _zoomNextGlide = false;
  bool _zooming = false;

  /// The screen follows at once. While the phone is still handling one step of
  /// a pinch, only the newest step is kept.
  void setZoom(double factor, {bool glide = false}) {
    final r = value.zoomRange;
    if (r == null || _closed) return;
    final f = factor.clamp(r.min, r.max).toDouble();
    if (f == value.zoom) return;
    _set(value.copyWith(zoom: f, message: value.message));
    _zoomNext = f;
    _zoomNextGlide = glide;
    unawaited(_sendZoom());
  }

  Future<void> _sendZoom() async {
    if (_zooming) return;
    _zooming = true;
    try {
      while (_zoomNext != null && !_closed) {
        final f = _zoomNext!;
        _zoomNext = null;
        await service.setZoom(f, glide: _zoomNextGlide);
      }
    } catch (_) {
      // The picture simply stays as it was. Recording is not affected.
    } finally {
      _zooming = false;
    }
  }

  /// Returns the trip to import, or null when nothing was recorded.
  Future<String?> stop() async {
    if (!_started) return null;
    _set(value.copyWith(phase: NativeState.finalizing));
    try {
      await service.stop();
    } catch (e) {
      // Sealed segments are still importable.
      _set(value.copyWith(message: _text(e)));
    }
    return service.isSample ? null : tripId;
  }

  void clearMessage() => _set(value.copyWith());

  void _onEvent(SurveyEvent e) {
    if (_closed) return;
    switch (e) {
      case StateEvent(:final state):
        if (state == NativeState.failed) {
          _set(value.copyWith(phase: state));
        } else if (value.phase != NativeState.finalizing) {
          _set(value.copyWith(phase: state, message: value.message));
        }
      case FixEvent(:final fix):
        _set(
          value.copyWith(
            fix: fix,
            fixAt: DateTime.now(),
            message: value.message,
          ),
        );
      case PreviewEvent(:final boxes, :final aspect):
        _set(
          value.copyWith(boxes: boxes, aspect: aspect, message: value.message),
        );
      case TimerEvent(:final recordedUs, :final distanceM):
        _set(
          value.copyWith(
            recordedUs: recordedUs,
            distanceM: distanceM,
            message: value.message,
          ),
        );
      case ThermalEvent(:final detectionSuspended):
        _set(
          value.copyWith(
            detectionSuspended: detectionSuspended,
            boxes: detectionSuspended ? const [] : value.boxes,
            message: detectionSuspended && !value.detectionSuspended
                ? 'The iPhone is hot. Objects will be found after the trip.'
                : null,
          ),
        );
      case ErrorEvent(:final code, :final message):
        _set(
          value.copyWith(
            message: message,
            block: code == 'capture_failed' && !value.active
                ? CaptureBlock.failed
                : value.block,
          ),
        );
      default:
    }
  }

  @override
  void dispose() {
    _closed = true;
    _sub.cancel();
    unawaited(service.close());
    super.dispose();
  }
}
