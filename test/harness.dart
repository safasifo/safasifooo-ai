import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safasifooo_ai/app/app.dart';
import 'package:safasifooo_ai/app/providers.dart';
import 'package:safasifooo_ai/data/db.dart';
import 'package:safasifooo_ai/features/map/map_model.dart';
import 'package:safasifooo_ai/features/map/survey_map.dart';
import 'package:safasifooo_ai/platform/survey_service.dart';
import 'package:safasifooo_ai/platform/video_engine.dart';

/// Stands in for the platform map and records what it was asked to draw.
class FakeMap {
  MapContent? content;
  MapTap? onTap;
  ValueChanged<List<MapPoint>>? onPoints;

  Widget build(
    MapContent c, {
    MapTap? onTap,
    ValueChanged<List<MapPoint>>? onPoints,
    Object? padding,
    Object? follow,
    Object? onUserPan,
    Object? initialBounds,
    Object? focus,
    Object? fitToken,
    Object? onBounds,
  }) {
    content = c;
    this.onTap = onTap;
    this.onPoints = onPoints;
    return const ColoredBox(color: Color(0xFF0A2436));
  }
}

typedef Harness = ({ProviderContainer c, FakeMap map});

Future<Harness> pumpApp(
  WidgetTester t, {
  required Size size,
  double text = 1,
  required String route,
  SurveyService? survey,
}) async {
  t.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2
    ..padding = size.width > size.height
        ? const FakeViewPadding(left: 118, right: 118, bottom: 42)
        : const FakeViewPadding(top: 118, bottom: 68);
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final map = FakeMap();
  final db = AppDatabase(NativeDatabase.memory());
  final c = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      surveyServiceProvider.overrideWithValue(
        survey ?? UnsupportedSurveyService(),
      ),
      playbackEngineProvider.overrideWithValue((_) => VirtualPlaybackEngine()),
      surveyMapProvider.overrideWithValue(map.build),
    ],
  );
  await t.runAsync(() async {
    await c.read(bootstrapProvider.future);
    final s = c.read(settingsProvider);
    await c.read(settingsProvider.notifier).set(s.copyWith(onboarded: true));
  });
  c.read(routerProvider).go(route);
  await t.pumpWidget(
    UncontrolledProviderScope(container: c, child: const SafasifoooApp()),
  );
  await settle(t);
  addTearDown(() async {
    c.dispose();
    await db.close();
  });
  return (c: c, map: map);
}

/// Lets real database work finish between frames.
Future<void> settle(WidgetTester t, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

/// Unmounts the app so that no timer outlives the test.
Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 40));
}

late Directory testRoot;

/// Real text widths and a private folder for each test file.
void setUpApp() {
  setUpAll(() async {
    testRoot = await Directory.systemTemp.createTemp('safasifooo');
    final f = FontLoader('Figtree')
      ..addFont(
        File('assets/fonts/Figtree.ttf').readAsBytes().then(ByteData.sublistView),
      );
    await f.load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => testRoot.path,
        );
  });
  tearDownAll(() => testRoot.delete(recursive: true));
}
