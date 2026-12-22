// Draws the app icons and launch image from the in-app logo.
// Run: flutter test tool/render_icons_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safasifooo_ai/widgets/brand.dart';

void main() {
  testWidgets('icons', (t) async {
    final key = GlobalKey();
    Future<void> draw(String path, Size px, Widget child) async {
      t.view
        ..physicalSize = px
        ..devicePixelRatio = 1;
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(key: key, child: child),
        ),
      );
      await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary)
            .toImage();
        final d = await img.toByteData(format: ui.ImageByteFormat.png);
        await File(path).writeAsBytes(d!.buffer.asUint8List());
      });
    }

    Widget icon(double s) => DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF12304A), Color(0xFF040C15)],
        ),
      ),
      child: Center(child: SLogo(size: s * .64, brackets: false)),
    );
    const set = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final c = jsonDecode(File('$set/Contents.json').readAsStringSync()) as Map;
    for (final i in c['images'] as List) {
      final s =
          double.parse((i['size'] as String).split('x').first) *
          double.parse((i['scale'] as String).replaceAll('x', ''));
      await draw('$set/${i['filename']}', Size(s, s), icon(s));
    }
    for (final (n, s) in [('', 1.0), ('@2x', 2.0), ('@3x', 3.0)]) {
      await draw(
        'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage$n.png',
        Size(160 * s, 141 * s),
        SLogo(size: 160 * s),
      );
    }
    for (final s in [192.0, 512.0]) {
      for (final k in ['', 'maskable-']) {
        await draw('web/icons/Icon-$k${s.round()}.png', Size(s, s), icon(s));
      }
    }
    await draw('web/favicon.png', const Size(32, 32), icon(32));
    t.view.reset();
  });
}
