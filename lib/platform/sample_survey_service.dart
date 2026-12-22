import 'dart:async';

import 'package:flutter/widgets.dart';

import '../domain/models.dart';
import '../domain/trip_data.dart';
import 'survey_api.g.dart';
import 'survey_service.dart';
import 'video_engine.dart';

/// Feeds the recording screen from a bundled sample journey so it can be
/// shown without driving. Nothing is saved, and the screen says so.
class SampleSurveyService extends UnsupportedSurveyService {
  SampleSurveyService(this.trip);
  final TripData trip;
  final _engine = VideoPlaybackEngine();
  final _events = StreamController<SurveyEvent>.broadcast();
  StreamSubscription<Object?>? _sub;
  int _recorded = 0, _last = 0, _lastFix = -usPerSecond;

  @override
  bool get isSupported => true;
  @override
  bool get isSample => true;
  @override
  Stream<SurveyEvent> get events => _events.stream;

  static final _ok = Capabilities(
    camera: PermissionState.granted,
    location: PermissionState.granted,
    freeBytes: 1 << 36,
    thermalLevel: 0,
    modelReady: true,
  );
  @override
  Future<Capabilities> capabilities() async => _ok;
  @override
  Future<Capabilities> requestPermissions({
    required bool camera,
    required bool location,
  }) async => _ok;

  @override
  Future<Capabilities> prepare(CaptureConfig config) async {
    await _engine.open(trip.timeline.segments);
    _sub = _engine.ticks.listen((t) {
      if (_events.isClosed) return;
      if (t.ended) {
        _engine
            .seek(trip.timeline.segments.first.id, 0, 0)
            .then((_) => _engine.play());
        _last = 0;
        return;
      }
      final us = trip.timeline.toPlayback(t.segmentId, t.localUs)!;
      if (us > _last) _recorded += us - _last;
      _last = us;
      final seg = trip.timeline.segmentById(t.segmentId)!;
      _events
        ..add(TimerEvent(_recorded, 0))
        ..add(
          PreviewEvent(
            trip.timeline.detectionsAt(t.segmentId, t.localUs).detections,
            seg.width! / seg.height!,
          ),
        );
      if ((us - _lastFix).abs() >= usPerSecond) {
        _lastFix = us;
        final l = trip.timeline.locateAt(us);
        if (l != null) {
          _events.add(
            FixEvent(
              NativeFix(
                utcUs: us,
                lat: l.point.lat,
                lon: l.point.lon,
                haccM: l.haccM,
                speedMps: l.speedMps,
                courseDeg: l.courseDeg,
              ),
            ),
          );
        }
      }
    });
    _events.add(const StateEvent(NativeState.ready, null));
    return _ok;
  }

  @override
  Future<void> start(String tripId, String title) async {
    await _engine.play();
    _events.add(StateEvent(NativeState.recording, tripId));
  }

  @override
  Future<void> pause() async {
    await _engine.pause();
    _events.add(const StateEvent(NativeState.paused, null));
  }

  @override
  Future<void> resume() async {
    await _engine.play();
    _events.add(const StateEvent(NativeState.recording, null));
  }

  @override
  Future<void> stop() async {
    await _engine.pause();
    if (!_events.isClosed) {
      _events.add(const StateEvent(NativeState.idle, null));
    }
  }

  @override
  Future<void> snapshot() async {}

  @override
  Future<void> close() async {
    await _sub?.cancel();
    await _engine.dispose();
    await _events.close();
  }

  @override
  Widget buildPreview(BuildContext context) => FittedBox(
    fit: BoxFit.cover,
    child: SizedBox(
      width: trip.timeline.segments.first.width!.toDouble(),
      height: trip.timeline.segments.first.height!.toDouble(),
      child: _engine.buildSurface(context),
    ),
  );
}
