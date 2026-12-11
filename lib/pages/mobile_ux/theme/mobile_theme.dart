import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/theme/web_style.dart';

/// Design tokens for the simulated phone's apps (Material 3 Expressive shapes with the
/// web view's light indigo palette).
abstract final class MobileTheme {
  static const Color seed = WebColors.accent;

  /// Light header gradient (pale indigo to off-white) behind the content sheet.
  static const Color headerDark = WebColors.surfaceTint;
  static const Color headerLight = WebColors.background;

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
    // Same light palette as the web view: off-white page, white cards, indigo accent.
    final scheme = ColorScheme.fromSeed(seedColor: seed).copyWith(
      primary: WebColors.accent,
      onPrimary: Colors.white,
      surface: WebColors.background,
      onSurface: WebColors.ink,
      onSurfaceVariant: WebColors.body,
      outline: WebColors.muted,
      outlineVariant: const Color(0x2214141F),
      surfaceContainerLowest: WebColors.surface,
      surfaceContainer: WebColors.surface,
      surfaceContainerHigh: WebColors.surfaceTint,
      primaryContainer: WebColors.surfaceTint,
      onPrimaryContainer: WebColors.accentDark,
      secondaryContainer: WebColors.surfaceTint,
      onSecondaryContainer: WebColors.accentDark,
      tertiaryContainer: WebColors.surfaceTint,
      onTertiaryContainer: WebColors.accentDark,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: GoogleFonts.interTextTheme(
        base.textTheme,
      ).apply(bodyColor: WebColors.ink, displayColor: WebColors.ink),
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
