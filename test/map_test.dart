import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safasifooo_ai/domain/geo.dart';
import 'package:safasifooo_ai/domain/models.dart';
import 'package:safasifooo_ai/features/map/map_model.dart';
import 'package:safasifooo_ai/features/map/map_style.dart';
import 'package:safasifooo_ai/features/replay/detection_overlay.dart';

import 'fixture.dart';

MapPoint pt(String k, double lon, {bool selected = false, bool reviewed = false}) =>
    MapPoint(
      key: k,
      point: GeoPoint(lon, 25.2),
      cls: AssetClass.car,
      selected: selected,
      reviewed: reviewed,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('clusters', () {
    test('every point appears exactly once at any zoom', () {
      final l = [for (var i = 0; i < 300; i++) pt('$i', 55.2 + (i * 7919 % 1000) * 1e-5)];
      for (var z = 8.0; z < 20; z += 1.5) {
        final keys = [for (final c in clusterPoints(l, z)) ...c.points.map((p) => p.key)];
        expect(keys.length, 300);
        expect(keys.toSet().length, 300);
      }
    });
    test('separate when zoomed in, together when zoomed out', () {
      final l = [pt('a', 55.2), pt('b', 55.201)];
      expect(clusterPoints(l, 18).length, 2);
      expect(clusterPoints(l, 10).length, 1);
    });
    test('objects seen from one spot stay together at full zoom', () {
      expect(clusterPoints([pt('a', 55.2), pt('b', 55.2)], 19).single.points.length, 2);
    });
    test('selected and reviewed points are never hidden in a cluster', () {
      final c = clusterPoints([
        pt('a', 55.2),
        pt('b', 55.2),
        pt('s', 55.2, selected: true),
        pt('r', 55.2, reviewed: true),
      ], 12);
      expect([for (final x in c) x.points.length]..sort(), [1, 1, 2]);
    });
  });

  test('heatmap keeps people and vehicles apart and counts what it omits', () {
    final d = canonicalTrip();
    final v = heatPoints(d.observations, (c) => c.isVehicle);
    final p = heatPoints(d.observations, (c) => c.isPerson);
    expect(v.points.length, 1);
    // P1 sits at 3 s, in the middle of the 4 s GPS gap.
    expect(p.points, isEmpty);
    expect(p.excluded, 1);
  });

  test('speed colours skip gaps and mark unknown speed', () {
    final s = speedPieces(canonicalTrip());
    expect(s.length, 6);
    expect(speedColor(null), unknownSpeedColor);
    expect(speedColor(0), speedBands.first.$2);
    expect(speedColor(19.9), speedBands[0].$2);
    expect(speedColor(20), speedBands[1].$2);
    expect(speedColor(140), speedBands.last.$2);
  });

  test('grid surrounds the data and is only used off the bundled maps', () {
    const b = GeoBounds(10.001, 50.001, 10.004, 50.002);
    final l = ((gridFor(b)['features']! as List).single as Map)['geometry'] as Map;
    final pts = [for (final a in l['coordinates'] as List) ...(a as List)];
    expect(pts.length, greaterThan(8));
    expect(pts.length, lessThan(200));
    expect(BaseMap.covers(b.center), isFalse);
    expect(BaseMap.covers(const GeoPoint(55.27, 25.2)), isTrue);
  });

  test('map style has no network source', () async {
    final m = await BaseMap.load(rootBundle);
    expect(m.styleJson, isNot(contains('http')));
    expect(m.styleJson, isNot(contains('"glyphs"')));
    expect(m.labels, isNotEmpty);
  });

  group('frame transform', () {
    test('boxes and hits agree for contain and cover', () {
      const box = BBox(.25, .5, .5, .25);
      const d = Detection(
        id: '1',
        segmentId: 'a',
        localUs: 0,
        cls: AssetClass.car,
        confidence: .9,
        box: box,
      );
      final fit = FrameTransform(const Size(1600, 900), const Size(800, 800));
      expect(fit.frame, const Rect.fromLTWH(0, 175, 800, 450));
      expect(fit.rect(box), const Rect.fromLTWH(200, 400, 400, 112.5));
      expect(fit.hit([d], const Offset(400, 450)), d);
      expect(fit.hit([d], const Offset(10, 10)), isNull);
      final cover = FrameTransform(
        const Size(1600, 900),
        const Size(450, 900),
        fit: BoxFit.cover,
      );
      expect(cover.frame, const Rect.fromLTWH(-575, 0, 1600, 900));
      expect(cover.rect(box), const Rect.fromLTWH(-175, 450, 800, 225));
    });
  });
}
