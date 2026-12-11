import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Light palette for the web experience (the simulated phone keeps its own theme).
abstract final class WebColors {
  /// Page background (warm off-white).
  static const Color background = Color(0xFFF7F7FB);

  /// Card surface.
  static const Color surface = Colors.white;

  /// Tonal fill for chips, pills and quiet panels.
  static const Color surfaceTint = Color(0xFFEEF0FF);

  /// Headings.
  static const Color ink = Color(0xFF14141F);

  /// Body text (>= 4.5:1 on white).
  static const Color body = Color(0xFF52526A);

  /// Secondary text such as dates and captions (>= 4.5:1 on white).
  static const Color muted = Color(0xFF6A6A80);

  /// Primary accent (indigo).
  static const Color accent = Color(0xFF4F46E5);

  /// Darker accent for text on tinted fills.
  static const Color accentDark = Color(0xFF3730A3);

  /// Secondary accent, used in gradients and highlights only.
  static const Color mint = Color(0xFF22C7A9);

  /// Warm accent, used in gradients only.
  static const Color peach = Color(0xFFFFB4A2);

  /// 1px card outline.
  static const Color hairline = Color(0x14141F0F);
}

/// Shared shape, shadow and type helpers for the web experience.
abstract final class WebStyle {
  static const double cardRadius = 28;
  static const double pillRadius = 100;

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 400);
  static const Curve curve = Curves.easeOutCubic;

  /// Soft layered shadow; stronger when [lifted] (hover).
  static List<BoxShadow> shadow({bool lifted = false}) => [
    BoxShadow(
      color: const Color(0xFF1B1B3A).withValues(alpha: lifted ? 0.10 : 0.05),
      blurRadius: lifted ? 36 : 24,
      offset: Offset(0, lifted ? 16 : 8),
    ),
    BoxShadow(color: const Color(0xFF1B1B3A).withValues(alpha: 0.04), blurRadius: 3, offset: const Offset(0, 1)),
  ];

  /// Display/heading face.
  static TextStyle display({double size = 28, FontWeight weight = FontWeight.w700, Color color = WebColors.ink}) =>
      GoogleFonts.plusJakartaSans(fontSize: size, fontWeight: weight, color: color, height: 1.15, letterSpacing: -0.5);

  /// Small monospaced eyebrow / caption face.
  static TextStyle mono({double size = 13, Color color = WebColors.accent, FontWeight weight = FontWeight.w500}) =>
      GoogleFonts.firaCode(fontSize: size, color: color, fontWeight: weight);
}
