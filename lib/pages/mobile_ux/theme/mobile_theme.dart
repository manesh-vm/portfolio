import 'package:flutter/material.dart';

/// Design tokens for the simulated phone's apps (Material 3 Expressive look:
/// tonal surfaces, large and varied corner radii, spring-like motion).
abstract final class MobileTheme {
  static const Color seed = Color(0xff1e6577);

  /// Header gradient behind the content sheet.
  static const Color headerDark = Color(0xff0d3441);
  static const Color headerLight = Color(0xff1e6577);

  // Shape scale.
  static const double radiusSheet = 28;
  static const double radiusCard = 24;
  static const double radiusMedium = 16;

  // Spacing scale.
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;

  /// Space reserved at the bottom of scrolling pages for the floating nav pill.
  static const double navClearance = 92;

  /// Emphasized deceleration, used for tab switches and enter transitions.
  static const Curve emphasized = Easing.emphasizedDecelerate;

  static ThemeData data() {
    final scheme = ColorScheme.fromSeed(seedColor: seed);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
      ).textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMedium)),
      ),
    );
  }

  /// Squircle (continuous corner) shape used for avatars and icon tiles.
  static ShapeBorder squircle(double radius, {BorderSide side = BorderSide.none}) =>
      ContinuousRectangleBorder(borderRadius: BorderRadius.circular(radius * 1.6), side: side);
}
