import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:safasifooo_ai/domain/geo.dart';
import 'package:safasifooo_ai/domain/models.dart';
import 'package:safasifooo_ai/domain/timeline.dart';
import 'package:safasifooo_ai/domain/trip_data.dart';

import 'fixture.dart';

Fix fix(int ms, double lon, {String s = 'A', double h = 5, double? v, double? c}) =>
    Fix(
      id: '$s$ms$h',
      segmentId: s,
      localUs: ms * 1000,
      point: GeoPoint(lon, 25.2),
      haccM: h,
      speedMps: v,
      courseDeg: c,
    );

TripTimeline line(List<Fix> f, [List<AnalysedFrame> fr = const []]) =>
    TripTimeline(
      segments: const [
        Segment(id: 'A', ordinal: 0, startUs: 0, durationUs: 60000000),
      ],
      fixes: f,
      frames: fr,
    );

void main() {
  final trip = canonicalTrip();
  final t = trip.timeline;

  group('section 10 fixture', () {
    test('seek to 1.5 s', () {
      final p = t.resolve(1500000)!;
      expect(p.segment.id, 'A');
      expect(p.localUs, 1500000);
      final l = t.locateAt(1500000)!;
      expect(l.point.lon, closeTo(55.27015, 1e-9));
      expect(l.point.lat, closeTo(25.2, 1e-9));
      expect(l.speedKmh, closeTo(39.6, 1e-6));
      expect(l.method, FixMethod.interpolated);
      expect(l.haccM, 5);
      expect(t.detectionsAt('A', 1500000).detections.single.trackId, 'L1');
    });

    test('S1 resolves to playback 7 s and host 111 s at 36 km/h', () {
      final o = trip.observation('S1')!;
      expect(o.playbackUs, 7000000);
      final p = t.resolve(o.playbackUs)!;
      expect(p.segment.id, 'B');
      expect(p.hostUs, 111000000);
      expect(t.locateAt(7000000)!.speedKmh, closeTo(36, 1e-9));
    });

    test('shared coordinate offers visits at 4 s and 7 s', () {
      final v = t.visitsNear(const GeoPoint(55.2704, 25.2), 3);
      expect(v.map((e) => e.playbackUs), [4000000, 7000000]);
      expect(
        v.map((e) {
          final p = t.resolve(e.playbackUs)!;
          return t.detectionsAt(p.segment.id, p.localUs).detections.single.key;
        }),
        ['C1', 'S1'],
      );
    });

    test('seek to 6 s is B at zero without interpolation through the pause', () {
      final p = t.resolve(6000000)!;
      expect(p.segment.id, 'B');
      expect(p.localUs, 0);
      expect(t.locateAt(6000000)!.method, FixMethod.measured);
      // The last instant of A only sees A's own fixes.
      expect(t.locateAt(5999999)!.fixA!.segmentId, 'A');
      expect(t.locateAt(5999999)!.method, FixMethod.nearby);
    });

    test('seek to 9 s shows P1 with no position', () {
      expect(t.detectionsAt('B', 3000000).detections.single.key, 'P1');
      expect(t.locateAt(9000000), isNull);
      expect(trip.observation('P1')!.location, isNull);
    });

    test('entire trip: four observations, three located, two share a point', () {
      expect(trip.observations, hasLength(4));
      final loc = trip.observations.where((o) => o.location != null).toList();
      expect(loc, hasLength(3));
      expect(
        trip.observation('C1')!.location!.point,
        trip.observation('S1')!.location!.point,
      );
    });

    test('route is never joined across the pause or the gap', () {
      expect(t.routePieces.map((p) => p.fixes.length), [6, 2, 1]);
    });

    test('100 random seeks agree with an independent reference', () {
      final r = Random(7);
      const a = [
        [0, 55.2700, 10], [1, 55.2701, 10], [2, 55.2702, 12], //
        [3, 55.2703, 12], [4, 55.2704, 10], [5, 55.2705, 10],
      ];
      for (var i = 0; i < 100; i++) {
        final us = r.nextInt(12000000);
        final s = us / 1e6;
        double? lon, v;
        if (s < 5) {
          final k = s.floor();
          lon = a[k][1] + (a[k + 1][1] - a[k][1]) * (s - k);
          v = a[k][2] + (a[k + 1][2] - a[k][2]) * (s - k);
        } else if (s < 6) {
          lon = 55.2705;
          v = 10;
        } else if (s <= 7) {
          lon = 55.2705 - 0.0001 * (s - 6);
          v = 10;
        } else if (s <= 8) {
          lon = 55.2704;
          v = 10;
        } else if (s >= 10) {
          lon = 55.2700;
          v = 10;
        }
        final l = t.locateAt(us);
        if (lon == null) {
          expect(l, isNull, reason: '$s');
        } else {
          expect(l!.point.lon, closeTo(lon, 1e-9), reason: '$s');
          expect(l.speedMps, closeTo(v!, 1e-6), reason: '$s');
        }
      }
    });
  });

  group('clips of one recording', () {
    TripTimeline two(int? contA, int? contB) => TripTimeline(
      segments: [
        Segment(id: 'a', ordinal: 0, startUs: 0, durationUs: 2500000, continuityId: contA),
        Segment(id: 'b', ordinal: 1, startUs: 2500000, durationUs: 2500000, continuityId: contB),
      ],
      fixes: [
        for (final (i, x) in [('a', 0), ('a', 1000000), ('a', 2000000), ('b', 500000), ('b', 1500000)].indexed)
          Fix(
            id: '$i',
            segmentId: x.$1,
            localUs: x.$2,
            point: GeoPoint(55 + i * .0001, 25),
            haccM: 5,
            speedMps: 10,
          ),
      ],
      frames: const [],
    );

    test('position is continuous where one clip follows another', () {
      final t = two(0, 0);
      expect(t.locateAt(2499999)!.point.lon, closeTo(55.00025, 1e-6));
      expect(t.locateAt(2500000)!.point.lon, closeTo(55.00025, 1e-6));
      expect(t.locateAt(2500000)!.method, FixMethod.interpolated);
      final whole = distanceM(const GeoPoint(55, 25), const GeoPoint(55.0004, 25));
      expect(t.connectedDistanceM, closeTo(whole, .01));
      expect(t.gpsCoveredUs, 4000000);
      expect(t.fixesOf('a').length, 3);
      expect(t.fixesOf('b').length, 2);
    });

    test('a pause is never bridged', () {
      for (final t in [two(0, 1), two(null, null)]) {
        expect(t.locateAt(2499999)!.method, FixMethod.nearby);
        expect(t.connectedDistanceM, lessThan(35));
        expect(t.gpsCoveredUs, 3000000);
      }
    });
  });

  group('quality rules', () {
    test('end of trip holds the last segment', () {
      expect(t.resolve(99000000)!.segment.id, 'B');
      expect(t.resolve(-5)!.playbackUs, 0);
    });
    test('duplicate timestamps keep the more accurate fix', () {
      final x = line([fix(0, 55.1, h: 20), fix(0, 55.2, h: 4)]);
      expect(x.locateAt(0)!.point.lon, 55.2);
    });
    test('poor and negative accuracy is rejected', () {
      expect(line([fix(0, 55.1, h: 31)]).locateAt(0), isNull);
      expect(line([fix(0, 55.1, h: -1)]).locateAt(0), isNull);
    });
    test('implausible jump breaks the route', () {
      final x = line([fix(0, 55.1), fix(1000, 55.2)]);
      expect(x.routePieces, hasLength(2));
      expect(x.locateAt(500000)!.method, FixMethod.nearby);
    });
    test('missing speed is never zero', () {
      final x = line([fix(0, 55.1, v: 5), fix(1000, 55.1001)]);
      expect(x.locateAt(500000)!.speedKmh, isNull);
    });
    test('course uses the shortest arc and longitude wraps', () {
      final x = line([fix(0, 55.1, c: 350), fix(1000, 55.1, c: 10)]);
      expect(x.locateAt(500000)!.courseDeg, closeTo(0, 1e-9));
      final p = lerpPoint(
        const GeoPoint(179.9999, 0),
        const GeoPoint(-179.9999, 0),
        .75,
      );
      expect(p.lon, closeTo(-179.99995, 1e-9));
    });
    test('stationary interval is one visit', () {
      final x = line([for (var i = 0; i < 20; i++) fix(i * 1000, 55.1)]);
      expect(x.visitsNear(const GeoPoint(55.1, 25.2), 5), hasLength(1));
      expect(x.connectedDistanceM, 0);
    });
  });

  group('frames', () {
    Detection d(String k, int ms, double x) => Detection(
      id: '$k$ms',
      segmentId: 'A',
      localUs: ms * 1000,
      cls: AssetClass.car,
      confidence: .9,
      box: BBox(x, .1, .1, .1),
      trackId: k,
    );
    AnalysedFrame f(int ms, int dur, List<Detection> l) => AnalysedFrame(
      id: 'f$ms',
      segmentId: 'A',
      localUs: ms * 1000,
      durationUs: dur * 1000,
      detections: l,
    );
    final x = line([], [
      f(0, 20, [d('c1', 0, .1), d('c2', 0, .7)]),
      f(150, 45, [d('c1', 150, .25)]),
      f(900, 33, []),
    ]);
    test('variable frame durations are honoured', () {
      expect(x.detectionsAt('A', 19999).detections, hasLength(2));
      expect(x.detectionsAt('A', 194999).detections.single.estimated, isFalse);
    });
    test('short gaps interpolate only matched tracks and say so', () {
      final r = x.detectionsAt('A', 75000).detections.single;
      expect(r.trackId, 'c1');
      expect(r.estimated, isTrue);
      expect(r.box.x, closeTo(.175, 1e-9));
    });
    test('unanalysed time and empty frames are distinct', () {
      expect(x.detectionsAt('A', 500000).coverage, FrameCoverage.notAnalysed);
      expect(x.detectionsAt('A', 910000).coverage, FrameCoverage.noDetections);
    });
  });

  test('stats use covered time only and exclude nothing silently', () {
    final s = computeStats(trip, const ObservationFilter());
    expect(s.observations, 0, reason: 'single-frame tracks are noise');
    final all = computeStats(trip, const ObservationFilter(minHits: 1));
    expect(all.observations, 4);
    expect(all.unlocated, 1);
    expect(all.maxKmh, closeTo(43.2, 1e-9));
    expect(all.gpsCoverage, closeTo(.5, 1e-9));
  });
}
