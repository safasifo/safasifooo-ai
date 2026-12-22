import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Colour tokens. Teal means "active", amber means "selected or uncertain",
/// red is kept for recording and destructive actions.
abstract final class SColors {
  static const navy = Color(0xFF081420);
  static const navyDeep = Color(0xFF040C15);
  static const surface = Color(0xFF122438);
  static const surfaceHigh = Color(0xFF1A3049);
  static const card = Color(0xFF0B1B2B);
  static const hairline = Color(0xFF22384E);
  static const teal = Color(0xFF40E2CA);
  static const tealDim = Color(0xFF1C6F68);
  static const amber = Color(0xFFF4B860);
  static const red = Color(0xFFFF3B30);
  static const white = Color(0xFFFFFFFF);
  static const muted = Color(0xFFA5B4C3);
  static const faint = Color(0xFF7C8EA0);
  static const track = Color(0xFF4A5A6A);
}

abstract final class SSpace {
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 24, xxl = 32;
  static const double touch = 44;
}

abstract final class SRadius {
  static const card = BorderRadius.all(Radius.circular(18));
  static const tile = BorderRadius.all(Radius.circular(14));
  static const thumb = BorderRadius.all(Radius.circular(9));
  static const pill = BorderRadius.all(Radius.circular(40));
}

abstract final class SMotion {
  static const fast = Duration(milliseconds: 160);
  static const normal = Duration(milliseconds: 280);
  static const curve = Curves.easeOutCubic;
}

abstract final class SText {
  static const _tab = [FontFeature.tabularFigures()];
  static const title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -.2,
    height: 1.2,
  );
  static const large = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    letterSpacing: -.5,
    height: 1.15,
  );
  static const heading = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.25,
  );
  static const body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );
  static const small = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.35,
    color: SColors.muted,
  );
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: SColors.muted,
  );
  static const number = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFeatures: _tab,
    height: 1.2,
  );
  static const metric = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    fontFeatures: _tab,
    letterSpacing: -.6,
    height: 1.1,
  );
  static const speed = TextStyle(
    fontSize: 58,
    fontWeight: FontWeight.w700,
    fontFeatures: _tab,
    letterSpacing: -2,
    height: 1,
  );
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: SColors.teal,
    onPrimary: SColors.navyDeep,
    secondary: SColors.amber,
    onSecondary: SColors.navyDeep,
    surface: SColors.navy,
    onSurface: SColors.white,
    surfaceContainerHighest: SColors.surfaceHigh,
    outline: SColors.hairline,
    error: SColors.red,
    onError: SColors.white,
  );
  final base = ThemeData(
    colorScheme: scheme,
    fontFamily: 'Figtree',
    scaffoldBackgroundColor: SColors.navy,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: SColors.white,
      displayColor: SColors.white,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: SColors.card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: SColors.track,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: SColors.teal,
      inactiveTrackColor: SColors.track,
      thumbColor: SColors.white,
      overlayColor: Color(0x3340E2CA),
      trackHeight: 5,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: SColors.surfaceHigh,
      contentTextStyle: SText.body.copyWith(color: SColors.white),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: SRadius.tile),
    ),
  );
}

const overlayStyle = SystemUiOverlayStyle(
  statusBarBrightness: Brightness.dark,
  statusBarIconBrightness: Brightness.light,
  statusBarColor: Colors.transparent,
  systemNavigationBarColor: SColors.navy,
);
