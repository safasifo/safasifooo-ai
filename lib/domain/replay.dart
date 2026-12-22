import 'dart:async';

import 'package:flutter/foundation.dart';

import 'models.dart';
import 'playback.dart';
import 'timeline.dart';

enum SeekOrigin { scrub, route, asset, list, chart, transport }

/// Everything the replay screen shows for one instant. Immutable, and the
/// only thing the video overlay, map, list and chart subscribe to.
@immutable
class ReplaySnapshot {
  const ReplaySnapshot({
    required this.tripId,
    required this.generation,
    required this.playbackUs,
    required this.segment,
    required this.localUs,
    required this.location,
    required this.frame,
    required this.playing,
    required this.seeking,
    this.selectedKey,
  });
  final String tripId;
  final int generation;
  final int playbackUs;
  final Segment segment;
  final int localUs;

  /// Null inside a GPS gap: no marker and no speed may be shown.
  final ObserverLocation? location;
  final FrameDetections frame;
  final bool playing;

  /// True while a seek is unconfirmed. Position is a preview and boxes are
  /// withheld, because the old picture may still be on screen.
  final bool seeking;
  final String? selectedKey;

  double? get speedKmh => location?.speedKmh;
  Detection? get selectedInFrame {
    for (final d in frame.detections) {
      if (d.key == selectedKey) return d;
    }
    return null;
  }
}

/// The only component allowed to start a seek.
class ReplayCoordinator {
  ReplayCoordinator({
    required this.tripId,
    required TripTimeline timeline,
    required this.engine,
  }) : _timeline = timeline {
    final p = timeline.resolve(0)!;
    snapshot = ValueNotifier(_derive(p, seeking: true));
    _sub = engine.ticks.listen(_onTick);
  }

  final String tripId;
  TripTimeline _timeline;
  TripTimeline get timeline => _timeline;
  final PlaybackEngine engine;
  late final ValueNotifier<ReplaySnapshot> snapshot;
  late final StreamSubscription<PlayerTick> _sub;

  /// Emits the last playback failure, if any.
  final ValueNotifier<Object?> error = ValueNotifier(null);

  int _generation = 0;
  bool _closed = false;
  bool _playing = false;
  bool _ended = false;
  bool _pending = false;
  bool _wasPlaying = false;
  bool _scrubbing = false;
  String? _selected;
  int? _queued;
  bool _busy = false;

  bool get isScrubbing => _scrubbing;

  /// Takes over new results, such as a finished analysis, without disturbing
  /// playback. The clips themselves must be the same.
  void updateTimeline(TripTimeline next) {
    if (_closed || identical(next, _timeline)) return;
    assert(next.durationUs == _timeline.durationUs);
    _timeline = next;
    _publish(next.resolve(snapshot.value.playbackUs)!, seeking: _pending);
  }

  Future<void> open() async {
    try {
      await engine.open(timeline.segments);
      if (_closed) return;
      await seekTo(0, SeekOrigin.transport);
    } catch (e) {
      if (!_closed) error.value = e;
      rethrow;
    }
  }

  // ---- transport ---------------------------------------------------------

  Future<void> play() async {
    if (_closed) return;
    if (_ended || snapshot.value.playbackUs >= timeline.durationUs - 50000) {
      await seekTo(0, SeekOrigin.transport);
      if (_closed) return;
    }
    _ended = false;
    _playing = true;
    _publish(timeline.resolve(snapshot.value.playbackUs)!, seeking: _pending);
    await engine.play();
  }

  Future<void> pause() async {
    if (_closed) return;
    _playing = false;
    _publish(timeline.resolve(snapshot.value.playbackUs)!, seeking: _pending);
    await engine.pause();
  }

  Future<void> toggle() => _playing ? pause() : play();

  // ---- seeking -----------------------------------------------------------

  /// Called when a drag starts. Playback pauses and its state is remembered.
  void beginScrub() {
    if (_scrubbing || _closed) return;
    _scrubbing = true;
    _wasPlaying = _playing;
    if (_playing) {
      _playing = false;
      unawaited(engine.pause());
    }
  }

  /// Provisional position while dragging. Player seeks are coalesced so only
  /// one is in flight and the newest target always wins.
  void scrubTo(int playbackUs) {
    if (_closed) return;
    unawaited(_request(playbackUs, coalesce: true));
  }

  Future<void> endScrub([int? playbackUs]) async {
    if (!_scrubbing || _closed) return;
    _scrubbing = false;
    await _request(playbackUs ?? snapshot.value.playbackUs, coalesce: false);
    if (_wasPlaying && !_closed && !_scrubbing) await play();
  }

  /// Explicit seek. [select] picks an observation once the frame is confirmed.
  Future<void> seekTo(int playbackUs, SeekOrigin origin, {String? select}) {
    if (select != null) _selected = select;
    return _request(playbackUs, coalesce: false);
  }

  Future<void> _request(int target, {required bool coalesce}) async {
    final p = timeline.resolve(target);
    if (p == null) return;
    final gen = ++_generation;
    _pending = true;
    _ended = false;
    _publish(p, seeking: true);
    if (coalesce && _busy) {
      _queued = p.playbackUs;
      return;
    }
    _queued = null;
    _busy = true;
    try {
      final r = await engine.seek(p.segment.id, p.localUs, gen);
      _confirm(r);
    } catch (e) {
      if (!_closed && gen == _generation) {
        _pending = false;
        error.value = e;
      }
    } finally {
      _busy = false;
      final q = _queued;
      if (q != null && !_closed) {
        _queued = null;
        unawaited(_request(q, coalesce: true));
      }
    }
  }

  void _confirm(SeekResult r) {
    // Callbacks from superseded seeks or a closed trip are discarded.
    if (_closed || r.generation != _generation) return;
    final s = timeline.segmentById(r.segmentId);
    if (s == null) return;
    _pending = false;
    _publish(
      TimelinePosition(s, r.localUs.clamp(0, s.durationUs)),
      seeking: false,
    );
  }

  void _onTick(PlayerTick t) {
    if (_closed || _pending || _scrubbing) return;
    final s = timeline.segmentById(t.segmentId);
    if (s == null) return;
    if (t.ended) {
      _ended = true;
      _playing = false;
    }
    _publish(
      TimelinePosition(s, t.localUs.clamp(0, s.durationUs)),
      seeking: false,
    );
  }

  // ---- selection ---------------------------------------------------------

  /// Selecting something already visible never changes the time.
  void select(String? key) {
    if (_closed) return;
    _selected = key;
    _publish(timeline.resolve(snapshot.value.playbackUs)!, seeking: _pending);
  }

  // ---- derivation --------------------------------------------------------

  void _publish(TimelinePosition p, {required bool seeking}) {
    if (_closed) return;
    snapshot.value = _derive(p, seeking: seeking);
  }

  ReplaySnapshot _derive(TimelinePosition p, {required bool seeking}) =>
      ReplaySnapshot(
        tripId: tripId,
        generation: _generation,
        playbackUs: p.playbackUs,
        segment: p.segment,
        localUs: p.localUs,
        location: timeline.locate(p.segment.id, p.localUs),
        frame: seeking
            ? const FrameDetections(FrameCoverage.notAnalysed, [])
            : timeline.detectionsAt(p.segment.id, p.localUs),
        playing: _playing,
        seeking: seeking,
        selectedKey: _selected,
      );

  Future<void> dispose() async {
    if (_closed) return;
    _closed = true;
    await _sub.cancel();
    await engine.dispose();
    snapshot.dispose();
    error.dispose();
  }
}
