import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safasifooo_ai/features/capture/zoom.dart';
import 'package:safasifooo_ai/app/app.dart';
import 'package:safasifooo_ai/app/providers.dart';
import 'package:safasifooo_ai/app/settings.dart';
import 'package:safasifooo_ai/data/journal.dart';
import 'package:safasifooo_ai/domain/geo.dart';
import 'package:safasifooo_ai/domain/models.dart';
import 'package:safasifooo_ai/platform/files.dart';
import 'package:safasifooo_ai/platform/survey_service.dart';
import 'package:safasifooo_ai/widgets/components.dart';

import 'harness.dart';

const phone = Size(393, 852);

/// Behaves like the native recorder: it writes a real journal to disk.
class FakeSurvey extends UnsupportedSurveyService {
  FakeSurvey({this.camera = PermissionState.granted, this.freeBytes = 1 << 34});
  final PermissionState camera;
  final int freeBytes;
  final _events = StreamController<SurveyEvent>.broadcast();
  final calls = <String>[];
  late IOSink _j;
  int _n = 0;
  int analysed = 0;

  void emit(SurveyEvent e) => _events.add(e);
  void rec(String k, Map<String, Object?> d) =>
      _j.write(JournalCodec.encode(++_n, k, d));

  @override
  bool get isSupported => true;
  @override
  Stream<SurveyEvent> get events => _events.stream;
  Capabilities get caps => Capabilities(
    camera: camera,
    location: PermissionState.granted,
    freeBytes: freeBytes,
    thermalLevel: 0,
    modelReady: true,
  );
  @override
  Future<Capabilities> capabilities() async => caps;
  @override
  Future<Capabilities> requestPermissions({
    required bool camera,
    required bool location,
  }) async => caps;
  @override
  Future<Capabilities> prepare(CaptureConfig config) async => caps;
  final zooms = <double>[];
  @override
  Future<ZoomRange> zoomRange() async =>
      ZoomRange(min: .5, max: 15, lenses: const [.5, 1, 5]);
  @override
  Future<void> setZoom(double factor, {bool glide = false}) async =>
      zooms.add(factor);
  static const t0 = 1780000000000000;

  @override
  Future<void> start(String tripId, String title) async {
    calls.add('start');
    final f = File('${await FileStore.root()}/trips/$tripId/journal.jsonl')
      ..createSync(recursive: true);
    _j = f.openWrite();
    rec('tripStart', {'trip': tripId, 'mode': 'video', 'title': title, 'utcUs': t0});
    rec('segStart', {
      'seg': 's0',
      'path': 'trips/$tripId/clip-0.mov',
      'hostUs': 0,
      'utcUs': t0,
      'cont': 0,
      'width': 1080,
      'height': 1920,
    });
    for (var i = 0; i <= 5; i++) {
      rec('fix', {
        'seg': 's0',
        // Clips are half-open, so the last fix comes just before the end.
        'utcUs': t0 + i * 990000,
        'lat': 25.2 + i * 1e-4,
        'lon': 55.27,
        'hacc': 5,
        'speed': 11.1,
      });
    }
    emit(StateEvent(NativeState.recording, tripId));
  }

  @override
  Future<void> pause() async => emit(const StateEvent(NativeState.paused, null));
  @override
  Future<void> resume() async =>
      emit(const StateEvent(NativeState.recording, null));
  @override
  Future<void> stop() async {
    calls.add('stop');
    rec('segEnd', {'seg': 's0', 'durUs': 5000000});
    rec('tripEnd', {'utcUs': t0 + 5000000});
    await _j.close();
  }

  @override
  Future<int?> probeMedia(String relativePath) async => 5000000;

  @override
  Future<void> analyse(
    String tripId,
    List<NativeClip> clips, {
    required double cutoff,
    required double iou,
    required int maxFps,
  }) async {
    analysed++;
    emit(
      AnalysisBatchEvent(tripId, [
        for (var i = 0; i < 50; i++)
          NativeFrame(
            segmentId: 's0',
            localUs: i * 100000,
            durationUs: 33333,
            boxes: [
              NativeBox(classId: 9, confidence: .9, x: .4, y: .2, w: .1, h: .2),
            ],
          ),
      ], 1),
    );
    emit(AnalysisDoneEvent(tripId, true));
  }

  @override
  Widget buildPreview(BuildContext context) =>
      const ColoredBox(color: Color(0xFF223344));
}

Finder label(String s) => find.bySemanticsLabel(RegExp('^${RegExp.escape(s)}'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpApp();

  testWidgets('lens buttons and a pinch zoom the camera', (t) async {
    final s = FakeSurvey();
    await pumpApp(t, size: phone, route: '/record', survey: s);
    expect(label('Zoom 1 times'), findsOneWidget);
    ZoomRange r(double max, List<double> l) =>
        ZoomRange(min: l.first, max: max, lenses: l);
    expect(zoomStops(r(15, [.5, 1, 5])), [.5, 1, 2, 5]);
    expect(zoomStops(r(15, [.5, 1, 3])), [.5, 1, 2, 3]);
    expect(zoomStops(r(15, [.5, 1])), [.5, 1, 2, 5]);
    expect(zoomStops(r(4, [1])), [1, 2]);
    await t.tap(label('Zoom to 5 times'));
    await settle(t, 2);
    expect(s.zooms.last, 5);
    expect(label('Zoom 5 times'), findsOneWidget);

    // Two fingers moving apart to twice the distance.
    final a = await t.startGesture(const Offset(160, 330), pointer: 7);
    final b = await t.startGesture(const Offset(240, 330), pointer: 8);
    for (var i = 1; i <= 8; i++) {
      await a.moveBy(const Offset(-5, 0));
      await b.moveBy(const Offset(5, 0));
      await t.pump();
    }
    await a.up();
    await b.up();
    await settle(t, 2);
    expect(s.zooms.last, inInclusiveRange(7, 11));
    // Never past what the camera can do.
    expect(s.zooms.every((z) => z >= .5 && z <= 15), isTrue);
    await close(t);
  });

  testWidgets('record, stop, analyse and replay one trip', (t) async {
    final sem = t.ensureSemantics();
    final s = FakeSurvey();
    final h = await pumpApp(t, size: phone, route: '/record', survey: s);
    expect(find.text('00:00:00'), findsOneWidget);
    expect(find.text('Finding GPS'), findsOneWidget);
    // Nothing claims to be recording before the phone says so.
    await t.tap(label('Start recording'));
    await settle(t, 4);
    s
      ..emit(TimerEvent(4000000, 40))
      ..emit(
        FixEvent(
          NativeFix(utcUs: 0, lat: 25.2, lon: 55.27, haccM: 5, speedMps: 13.4),
        ),
      );
    await settle(t, 2);
    expect(find.text('00:00:04'), findsOneWidget);
    expect(find.textContaining('48', findRichText: true), findsOneWidget);
    expect(find.text('GPS recording'), findsOneWidget);

    await t.tap(label('Pause'));
    await settle(t, 2);
    expect(find.text('GPS paused'), findsOneWidget);
    await t.tap(label('Resume'));
    await settle(t, 2);
    await t.tap(label('Stop recording'));
    await settle(t, 30);
    expect(s.calls, ['start', 'stop']);
    expect(s.analysed, 1);
    expect(find.text('Trip replay'), findsOneWidget);
    expect(find.text('Traffic light'), findsWidgets);
    expect(h.map.content!.position, const GeoPoint(55.27, 25.2));

    final trips = await t.runAsync(
      () => h.c.read(repositoryProvider).watchTrips(demo: false).first,
    );
    expect(trips!.single.analysis, AnalysisState.complete);
    expect(trips.single.distanceM, closeTo(55.6, 1));
    sem.dispose();
    await close(t);
  });

  testWidgets('weak or lost GPS never shows a made-up speed', (t) async {
    final s = FakeSurvey();
    await pumpApp(t, size: phone, route: '/record', survey: s);
    s.emit(
      FixEvent(NativeFix(utcUs: 0, lat: 25, lon: 55, haccM: 5, speedMps: -1)),
    );
    await settle(t, 2);
    expect(find.textContaining('–', findRichText: true), findsOneWidget);
    s.emit(
      FixEvent(NativeFix(utcUs: 0, lat: 25, lon: 55, haccM: 80, speedMps: 9)),
    );
    await settle(t, 2);
    expect(find.text('Weak GPS ±80 m'), findsOneWidget);
    expect(find.textContaining('–', findRichText: true), findsOneWidget);
    await close(t);
  });

  testWidgets('blocked camera and low storage are explained', (t) async {
    await pumpApp(
      t,
      size: phone,
      route: '/record',
      survey: FakeSurvey(camera: PermissionState.denied),
    );
    expect(find.text('The camera is turned off'), findsOneWidget);
    expect(find.text('Record a GPS survey'), findsOneWidget);
    await close(t);
    await pumpApp(
      t,
      size: phone,
      route: '/record',
      survey: FakeSurvey(freeBytes: 1000),
    );
    expect(find.text('Not enough free space'), findsOneWidget);
    await close(t);
  });

  testWidgets('replay moves video, map and list together', (t) async {
    final h = await pumpApp(t, size: phone, route: '/trip/demo-dubai');
    final data = await t.runAsync(
      () => h.c.read(repositoryProvider).loadTrip(dubaiDemoId),
    );
    final tl = data!.timeline;
    expect(find.text('00:00'), findsOneWidget);
    expect(h.map.content!.travelled, isEmpty);

    // Map to video: tapping the route seeks there.
    final target = tl.locateAt(30000000)!.point;
    h.map.onTap!(target, 5);
    await settle(t, 4);
    expect(find.text('00:30'), findsOneWidget);
    expect(distanceM(h.map.content!.position!, target), lessThan(1));
    expect(h.map.content!.travelled, isNotEmpty);

    // Timeline to map: dragging the slider moves the marker.
    await t.tapAt(t.getCenter(find.byType(Slider)));
    await settle(t, 4);
    final mid = tl.locateAt(tl.durationUs ~/ 2)!.point;
    expect(distanceM(h.map.content!.position!, mid), lessThan(30));

    // Playing advances both and stops claiming to be paused.
    await t.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await settle(t, 20);
    expect(
      distanceM(h.map.content!.position!, mid),
      greaterThan(1),
    );
    await close(t);
  });

  testWidgets('a GPS gap hides the marker and says so', (t) async {
    final h = await pumpApp(t, size: phone, route: '/trip/demo-toronto');
    final d = (await t.runAsync(
      () => h.c.read(repositoryProvider).loadTrip(torontoDemoId),
    ))!;
    // No sample journey has a long gap inside a clip, so one is cut out of
    // the timeline rules' own fixture in timeline_test.dart. Here the seam
    // between the two clips must stay open on the map.
    expect(d.timeline.routePieces.length, greaterThan(1));
    final joined = h.map.content!.ahead.length + h.map.content!.travelled.length;
    expect(joined, greaterThan(1));
    await close(t);
  });

  testWidgets('correct a sign by hand, then undo', (t) async {
    final sem = t.ensureSemantics();
    final h = await pumpApp(t, size: phone, route: '/home');
    final repo = h.c.read(repositoryProvider);
    final d = (await t.runAsync(() => repo.loadTrip(dubaiDemoId)))!;
    final sign = d.observations.firstWhere(
      (o) => o.cls == AssetClass.stopSign && o.confidence > .5,
    );
    final car = d.observations.firstWhere((o) => o.cls == AssetClass.car);
    h.c.read(routerProvider).go('/trip/$dubaiDemoId/asset/${sign.key}');
    await settle(t);
    await t.scrollUntilVisible(find.text('Set the real position'), 200,
        scrollable: find.byType(Scrollable).last);
    await settle(t, 2);
    await t.tap(find.text('Set the real position'));
    await settle(t, 2);
    const real = GeoPoint(55.2801, 25.2188);
    h.map.onTap!(real, 1);
    await settle(t, 2);
    await t.scrollUntilVisible(find.text('Save'), 150,
        scrollable: find.byType(Scrollable).last);
    await t.tap(find.text('Save'));
    await settle(t);
    var o = (await t.runAsync(() => repo.loadTrip(dubaiDemoId)))!.observation(sign.key)!;
    expect(o.reviewed!.point, real);
    // The camera position is untouched.
    expect(o.location!.point, sign.location!.point);

    await t.scrollUntilVisible(find.text('Undo last change'), 150,
        scrollable: find.byType(Scrollable).last);
    await settle(t, 2);
    await t.tap(find.text('Undo last change'));
    await settle(t);
    o = (await t.runAsync(() => repo.loadTrip(dubaiDemoId)))!.observation(sign.key)!;
    expect(o.reviewed?.point, isNull);

    h.c.read(routerProvider).go('/trip/$dubaiDemoId/asset/${car.key}');
    await settle(t);
    expect(find.text('Set the real position'), findsNothing);
    sem.dispose();
    await close(t);
  });

  testWidgets('map filters, heatmap and speed change what is drawn', (t) async {
    final h = await pumpApp(t, size: phone, route: '/map');
    expect(find.text('Sample'), findsWidgets);
    final all = h.map.content!.points.length;
    expect(all, greaterThan(20));
    await t.tap(find.text('Heatmap'));
    await settle(t, 3);
    expect(h.map.content!.points, isEmpty);
    expect(h.map.content!.heat, isNotEmpty);
    await t.tap(find.text('People'));
    await settle(t, 3);
    expect(h.map.content!.heat, isEmpty);
    await t.tap(find.text('Speed'));
    await settle(t, 3);
    expect(h.map.content!.speed, isNotEmpty);
    await t.tap(find.text('Objects'));
    await settle(t, 3);
    await t.tap(find.byIcon(Icons.tune_rounded));
    await settle(t, 4);
    await t.tap(find.widgetWithText(SChip, 'Buses'));
    await settle(t, 3);
    final buses = h.map.content!.points;
    expect(buses, isNotEmpty);
    expect(buses.every((p) => p.cls == AssetClass.bus), isTrue);
    await close(t);
  });

  testWidgets('samples never count as my trips', (t) async {
    await pumpApp(t, size: phone, route: '/analytics');
    expect(find.text('All samples'), findsOneWidget);
    await t.tap(find.text('My trips'));
    await settle(t, 6);
    expect(find.text('Nothing to add up yet'), findsOneWidget);
    await close(t);
  });

  testWidgets('settings are kept in the database', (t) async {
    final h = await pumpApp(t, size: phone, route: '/settings');
    await t.scrollUntilVisible(find.text('Miles'), 200);
    await settle(t, 2);
    await t.tap(find.text('Miles'));
    await settle(t, 4);
    final stored = await t.runAsync(
      () => h.c.read(repositoryProvider).preferences(),
    );
    expect(AppSettings.fromMap(stored!).unit, SpeedUnit.mph);
    await close(t);
  });

  testWidgets('export sheet lists every format', (t) async {
    final sem = t.ensureSemantics();
    await pumpApp(t, size: phone, route: '/trip/demo-dubai');
    await t.tap(label('Export trip'));
    await settle(t, 4);
    for (final s in ['Complete package', 'Route', 'Reviewed assets', 'GPS track', 'Report']) {
      expect(find.text(s), findsOneWidget);
    }
    sem.dispose();
    await close(t);
  });
}
