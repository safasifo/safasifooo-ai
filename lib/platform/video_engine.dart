import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../domain/models.dart';
import '../domain/playback.dart';
import 'files.dart';

/// Plays the trip's clips back to back through `video_player`, which uses
/// AVPlayer with zero-tolerance seeks on iOS.
class VideoPlaybackEngine implements PlaybackEngine {
  List<Segment> _segments = const [];
  final Map<String, Future<VideoPlayerController>> _players = {};
  final _ticks = StreamController<PlayerTick>.broadcast();
  final ValueNotifier<VideoPlayerController?> _current = ValueNotifier(null);
  Timer? _poll;
  int _index = 0;
  bool _playing = false, _closed = false, _polling = false;
  double _rate = 1;

  @override
  Stream<PlayerTick> get ticks => _ticks.stream;

  Future<VideoPlayerController> _player(int i) =>
      _players.putIfAbsent(_segments[i].id, () async {
        final path = _segments[i].mediaPath;
        if (path == null) throw StateError('Segment has no video');
        final c = FileStore.video(path);
        await c.initialize();
        return c;
      });

  @override
  Future<void> open(List<Segment> segments) async {
    _segments = segments;
    _current.value = await _player(0);
    _preload(1);
  }

  /// Keeps the neighbouring clip ready and drops the others.
  void _preload(int i) {
    if (i < _segments.length) _player(i).ignore();
    for (final (k, s) in _segments.indexed) {
      if ((k - _index).abs() <= 1 || !_players.containsKey(s.id)) continue;
      _players.remove(s.id)!.then((c) => c.dispose()).ignore();
    }
  }

  @override
  Future<SeekResult> seek(String segmentId, int localUs, int generation) async {
    final i = _segments.indexWhere((s) => s.id == segmentId);
    final c = await _player(i);
    if (_closed) return SeekResult(segmentId, localUs, generation);
    if (i != _index) {
      await _current.value?.pause();
      _index = i;
      _preload(i + 1);
    }
    // The player takes milliseconds. Rounding up keeps a frame-start target
    // inside its own frame instead of the previous one.
    final dur = c.value.duration.inMilliseconds;
    final ms = ((localUs + 999) ~/ 1000).clamp(0, dur > 1 ? dur - 1 : 0);
    await c.seekTo(Duration(milliseconds: ms));
    if (kIsWeb) await _webSeekSettled(c);
    _current.value = c;
    return SeekResult(segmentId, localUs, generation);
  }

  /// The browser plugin returns before the frame is decoded.
  static Future<void> _webSeekSettled(VideoPlayerController c) =>
      Future<void>.delayed(const Duration(milliseconds: 90));

  @override
  Future<void> play() async {
    _playing = true;
    final c = await _player(_index);
    if (_closed || !_playing) return;
    if (_rate != 1) await c.setPlaybackSpeed(_rate);
    await c.play();
    _poll ??= Timer.periodic(const Duration(milliseconds: 33), (_) => _tick());
  }

  Future<void> _tick() async {
    if (_polling || !_playing || _closed) return;
    _polling = true;
    try {
      final i = _index;
      final c = await _player(i);
      final pos = await c.position;
      if (pos == null || _closed || !_playing || i != _index) return;
      final s = _segments[i];
      final end = c.value.duration < Duration(microseconds: s.durationUs)
          ? c.value.duration.inMicroseconds
          : s.durationUs;
      if (pos.inMicroseconds < end - 30000) {
        _ticks.add(PlayerTick(s.id, pos.inMicroseconds));
        return;
      }
      if (i + 1 < _segments.length) {
        final n = await _player(i + 1);
        await n.seekTo(Duration.zero);
        if (_closed || !_playing || i != _index) return;
        _index = i + 1;
        _current.value = n;
        await n.play();
        await c.pause();
        _preload(i + 2);
        _ticks.add(PlayerTick(_segments[_index].id, 0));
      } else {
        await pause();
        _ticks.add(PlayerTick(s.id, s.durationUs, ended: true));
      }
    } finally {
      _polling = false;
    }
  }

  @override
  Future<void> pause() async {
    _playing = false;
    _poll?.cancel();
    _poll = null;
    if (_players.containsKey(_segments[_index].id)) {
      await (await _player(_index)).pause();
    }
  }

  @override
  Future<void> setRate(double rate) async {
    _rate = rate;
    if (_playing) await _current.value?.setPlaybackSpeed(rate);
  }

  @override
  Widget buildSurface(BuildContext context) => ValueListenableBuilder(
    valueListenable: _current,
    builder: (_, c, _) => c == null
        ? const ColoredBox(color: Colors.black)
        : VideoPlayer(c, key: ObjectKey(c)),
  );

  @override
  Future<void> dispose() async {
    if (_closed) return;
    _closed = true;
    _poll?.cancel();
    _current.value = null;
    for (final f in _players.values) {
      f.then((c) => c.dispose()).ignore();
    }
    _players.clear();
    await _ticks.close();
  }
}

/// Animates GPS-only trips on a clock without media.
class VirtualPlaybackEngine implements PlaybackEngine {
  List<Segment> _segments = const [];
  final _ticks = StreamController<PlayerTick>.broadcast();
  final _watch = Stopwatch();
  Timer? _timer;
  int _base = 0;
  double _rate = 1;

  int get _now => _base + (_watch.elapsedMicroseconds * _rate).round();

  @override
  Future<void> open(List<Segment> segments) async => _segments = segments;

  @override
  Future<SeekResult> seek(String segmentId, int localUs, int generation) async {
    final s = _segments.firstWhere((s) => s.id == segmentId);
    _base = s.startUs + localUs;
    _watch.reset();
    return SeekResult(segmentId, localUs, generation);
  }

  @override
  Future<void> play() async {
    _watch.start();
    _timer ??= Timer.periodic(const Duration(milliseconds: 33), (_) => _tick());
  }

  void _tick() {
    final t = _now;
    if (t >= _segments.last.endUs) {
      pause();
      _ticks.add(
        PlayerTick(_segments.last.id, _segments.last.durationUs, ended: true),
      );
      return;
    }
    final s = _segments.lastWhere((s) => s.startUs <= t);
    _ticks.add(PlayerTick(s.id, t - s.startUs));
  }

  @override
  Future<void> pause() async {
    _base = _now;
    _watch
      ..stop()
      ..reset();
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> setRate(double rate) async {
    _base = _now;
    _watch.reset();
    _rate = rate;
  }

  @override
  Stream<PlayerTick> get ticks => _ticks.stream;
  @override
  Widget buildSurface(BuildContext context) => const SizedBox.shrink();
  @override
  Future<void> dispose() async {
    _timer?.cancel();
    await _ticks.close();
  }
}
