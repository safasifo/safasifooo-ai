import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safasifooo_ai/app/app.dart';

import 'harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpApp();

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
