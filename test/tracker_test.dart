import 'package:flutter_test/flutter_test.dart';
import 'package:safasifooo_ai/domain/models.dart';
import 'package:safasifooo_ai/domain/tracker.dart';

Detection det(double x, {AssetClass c = AssetClass.car, double p = .8, int us = 0}) =>
    Detection(
      id: '$x$us',
      segmentId: 'A',
      localUs: us,
      cls: c,
      confidence: p,
      box: BBox(x, .4, .1, .1),
    );

void main() {
  test('two cars with the same label keep separate identities', () {
    final t = ObjectTracker();
    late List<Detection> out;
    for (var i = 0; i < 10; i++) {
      out = t.update('A', i * 100000, [
        det(.1 + i * .01, us: i),
        det(.7 - i * .01, us: i),
      ]);
    }
    expect(out.map((d) => d.trackId).toSet(), {'t1', 't2'});
    expect(t.finish(), hasLength(2));
  });

  test('a car briefly labelled truck stays one car', () {
    final t = ObjectTracker();
    for (var i = 0; i < 6; i++) {
      t.update('A', i * 100000, [
        det(.3, c: i == 3 ? AssetClass.truck : AssetClass.car),
      ]);
    }
    final r = t.finish().single;
    expect(r.cls, AssetClass.car);
    expect(r.hits, 6);
  });

  test('incompatible classes never merge', () {
    final t = ObjectTracker();
    t.update('A', 0, [det(.3)]);
    final o = t.update('A', 100000, [det(.3, c: AssetClass.person)]);
    expect(o.single.trackId, 't2');
  });

  test('tracks expire by elapsed time and never cross a segment', () {
    final t = ObjectTracker();
    t.update('A', 0, [det(.3)]);
    expect(t.update('A', 700000, [det(.3)]).single.trackId, 't1');
    expect(t.update('A', 1600000, [det(.3)]).single.trackId, 't2');
    expect(t.update('B', 1700000, [det(.3)]).single.trackId, 't3');
  });

  test('trees, billboards and buildings may start with a lower score', () {
    final t = ObjectTracker();
    expect(t.update('A', 0, [det(.3, p: .22, c: AssetClass.tree)]), hasLength(1));
    expect(t.update('B', 0, [det(.3, p: .18, c: AssetClass.tree)]), isEmpty);
    expect(AssetClass.car.threshold(.5), .5);
    expect(AssetClass.billboard.threshold(.5), closeTo(.2, 1e-9));
    expect(AssetClass.building.threshold(.25), .15);
  });

  test('weak boxes continue a track but cannot start one', () {
    final t = ObjectTracker();
    expect(t.update('A', 0, [det(.3, p: .3)]), isEmpty);
    t.update('A', 100000, [det(.3, p: .6)]);
    expect(t.update('A', 200000, [det(.3, p: .3)]), hasLength(1));
  });

  test('representative prefers a confident box inside the frame', () {
    final t = ObjectTracker();
    t.update('A', 0, [det(.3, p: .7)]);
    t.update('A', 100000, [det(.3, p: .95, us: 1)]);
    t.update('A', 200000, [det(.3, p: .6, us: 2)]);
    expect(t.finish().single.representative.confidence, .95);
  });
}
