// Opens the main screens of the real app on a simulator or iPhone, with the
// real map, video player and database. The iPhone build workflow takes
// pictures of the screen while this runs.
//
//   flutter test integration_test/tour_test.dart -d <device>
//
// The workflow starts the built test app by itself and reads its log.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safasifooo_ai/app/app.dart';
import 'package:safasifooo_ai/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> hold(WidgetTester t, int seconds) async {
    for (var i = 0; i < seconds * 4; i++) {
      await t.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> waitFor(WidgetTester t, Finder f, {int seconds = 60}) async {
    for (var i = 0; i < seconds * 4; i++) {
      if (f.evaluate().isNotEmpty) return;
      await t.pump(const Duration(milliseconds: 250));
    }
    fail('Not shown after $seconds s: $f');
  }

  testWidgets('tour of the app with the sample journeys', (t) async {
    void step(String s) => debugPrint('TOUR $s');
    step('start');
    app.main();
    await waitFor(t, find.text('Start exploring'));
    step('welcome');
    await hold(t, 12);
    await t.tap(find.text('Start exploring'));
    await waitFor(t, find.text('Start trip'));
    step('home');
    await hold(t, 12);

    final router = ProviderScope.containerOf(t.element(find.text('Start trip')))
        .read(routerProvider);

    for (final trip in ['demo-dubai', 'demo-toronto']) {
      step(trip);
      router.go('/trip/$trip');
      await waitFor(t, find.text('Trip replay'));
      final play = find.byIcon(Icons.play_arrow_rounded);
      await waitFor(t, play);
      await hold(t, 14);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('00:00'), findsOneWidget);
      await t.tap(play.first);
      step('$trip playing');
      await hold(t, 14);
      expect(find.text('00:00'), findsNothing, reason: 'the video moves');
    }

    for (final r in [
      '/map',
      '/analytics',
      '/trips',
      '/record',
      '/smart-photo',
    ]) {
      step(r);
      router.go(r);
      await hold(t, 14);
      expect(t.takeException(), isNull, reason: r);
    }
  });
}
