import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart'
    show MapLibreJsSource, MapLibreMap;
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/licences.dart';
import 'app/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(overlayStyle);
  if (kIsWeb) {
    // The browser preview serves its own copy of the map library.
    MapLibreMap.webLibrarySource = MapLibreJsSource.urls(
      scriptUrl: './vendor/maplibre-gl.mjs',
      styleUrl: './vendor/maplibre-gl.css',
    );
  }
  registerBundledLicences();
  runApp(const ProviderScope(child: SafasifoooApp()));
}
