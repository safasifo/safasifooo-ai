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
      surveyServiceProvider.overrideWithValue(UnsupportedSurveyService()),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final f = FontLoader('Figtree')
      ..addFont(
        File('assets/fonts/Figtree.ttf').readAsBytes().then(ByteData.sublistView),
      );
    await f.load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
  });

  const sizes = {
    'iPhone SE': Size(375, 667),
    'iPhone 16': Size(393, 852),
    'iPhone Pro Max': Size(440, 956),
    'landscape': Size(852, 393),
  };
  const routes = [
    '/welcome',
    '/home',
    '/map',
    '/trips',
    '/analytics',
    '/trip/demo-dubai',
    '/trip/demo-toronto',
    '/record',
    '/record?mode=gps',
    '/smart-photo',
    '/gallery',
    '/settings',
    '/about',
    '/trip/missing',
  ];
  for (final z in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('${z.key} at text ${scale}x lays out every screen', (t) async {
        final h = await pumpApp(t, size: z.value, text: scale, route: '/home');
        expect(t.takeException(), isNull, reason: '/home');
        for (final r in routes) {
          h.c.read(routerProvider).go(r);
          await settle(t, 8);
          expect(t.takeException(), isNull, reason: r);
          // Scrolls everything into view, which is where overflows hide.
          final list = find.byType(Scrollable).hitTestable();
          if (list.evaluate().isNotEmpty) {
            await t.drag(list.first, const Offset(0, -2500), warnIfMissed: false);
            await settle(t, 2);
            expect(t.takeException(), isNull, reason: '$r scrolled');
          }
        }
        await close(t);
      });
    }
  }
}
