import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safasifooo_ai/domain/models.dart';
import 'package:safasifooo_ai/domain/playback.dart';
import 'package:safasifooo_ai/domain/replay.dart';

import 'fixture.dart';

/// Lets a test decide when, and in which order, seeks are confirmed.
class ManualEngine implements PlaybackEngine {
  final pending = <({String seg, int us, int gen, Completer<SeekResult> c})>[];
  final _ticks = StreamController<PlayerTick>.broadcast(sync: true);
  bool playing = false, disposed = false;
  bool auto = false;

  @override
  Future<void> open(List<Segment> segments) async {}
  @override
  Future<SeekResult> seek(String s, int us, int gen) {
    if (auto) return Future.value(SeekResult(s, us, gen));
    final c = Completer<SeekResult>();
    pending.add((seg: s, us: us, gen: gen, c: c));
    return c.future;
  }

  void confirm(int i) {
    final p = pending[i];
    p.c.complete(SeekResult(p.seg, p.us, p.gen));
  }

  void tick(String s, int us, {bool ended = false}) =>
      _ticks.add(PlayerTick(s, us, ended: ended));
  @override
  Future<void> play() async => playing = true;
  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> setRate(double rate) async {}
  @override
  Stream<PlayerTick> get ticks => _ticks.stream;
  @override
  Widget buildSurface(BuildContext context) => const SizedBox();
  @override
  Future<void> dispose() async => disposed = true;
}

void main() {
  late ManualEngine e;
  late ReplayCoordinator c;
  setUp(() {
    e = ManualEngine();
    final t = canonicalTrip();
    c = ReplayCoordinator(tripId: 'x', timeline: t.timeline, engine: e);
  });
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('7, 9, 1.5 confirmed in reverse order ends on L1 at 1.5 s', () async {
    for (final s in [7.0, 9.0, 1.5]) {
      unawaited(c.seekTo(secondsToUs(s), SeekOrigin.transport));
    }
    expect(e.pending, hasLength(3));
    e.confirm(2);
    await settle();
    e.confirm(1);
    e.confirm(0);
    await settle();
    final s = c.snapshot.value;
    expect(s.playbackUs, 1500000);
    expect(s.seeking, isFalse);
    expect(s.frame.detections.single.key, 'L1');
    expect(s.location!.point.lon, closeTo(55.27015, 1e-9));
  });

  test('boxes are withheld until the frame is confirmed', () async {
    unawaited(c.seekTo(1500000, SeekOrigin.scrub));
    expect(c.snapshot.value.playbackUs, 1500000);
    expect(c.snapshot.value.location, isNotNull);
    expect(c.snapshot.value.frame.detections, isEmpty);
    e.confirm(0);
    await settle();
    expect(c.snapshot.value.frame.detections, hasLength(1));
  });

  test('fast drags coalesce to one in-flight seek and the newest wins', () async {
    c.beginScrub();
    for (var i = 1; i <= 40; i++) {
      c.scrubTo(i * 100000);
    }
    expect(e.pending, hasLength(1));
    e.confirm(0);
    await settle();
    expect(e.pending, hasLength(2));
    expect(e.pending[1].us, 4000000);
    e.confirm(1);
    await settle();
    expect(c.snapshot.value.frame.detections.single.key, 'C1');
  });

  test('scrub remembers and restores playback', () async {
    e.auto = true;
    await c.play();
    c.beginScrub();
    expect(e.playing, isFalse);
    c.scrubTo(2000000);
    await c.endScrub(7000000);
    expect(e.playing, isTrue);
    expect(c.snapshot.value.playbackUs, 7000000);
  });

  test('ticks during a pending seek are ignored', () async {
    unawaited(c.seekTo(7000000, SeekOrigin.asset, select: 'S1'));
    e.tick('A', 200000);
    expect(c.snapshot.value.playbackUs, 7000000);
    e.confirm(0);
    await settle();
    expect(c.snapshot.value.selectedInFrame!.key, 'S1');
    e.tick('B', 1100000);
    expect(c.snapshot.value.playbackUs, 7100000);
  });

  test('selecting a visible box does not move time', () async {
    e.auto = true;
    await c.seekTo(4000000, SeekOrigin.transport);
    final g = c.snapshot.value.generation;
    c.select('C1');
    expect(c.snapshot.value.playbackUs, 4000000);
    expect(c.snapshot.value.generation, g);
    expect(c.snapshot.value.selectedInFrame, isNotNull);
  });

  test('gap shows no location; end of stream stops and restarts', () async {
    e.auto = true;
    await c.seekTo(9000000, SeekOrigin.transport);
    expect(c.snapshot.value.location, isNull);
    expect(c.snapshot.value.speedKmh, isNull);
    await c.play();
    e.tick('B', 6000000, ended: true);
    expect(c.snapshot.value.playing, isFalse);
    expect(c.snapshot.value.playbackUs, 12000000);
    await c.play();
    expect(c.snapshot.value.playbackUs, 0);
  });

  test('an old trip cannot update the open one', () async {
    unawaited(c.seekTo(7000000, SeekOrigin.transport));
    final other = ReplayCoordinator(
      tripId: 'y',
      timeline: canonicalTrip().timeline,
      engine: ManualEngine(),
    );
    final before = other.snapshot.value;
    await c.dispose();
    e.confirm(0);
    e.tick('A', 1);
    await settle();
    expect(other.snapshot.value, same(before));
    expect(e.disposed, isTrue);
  });
}
