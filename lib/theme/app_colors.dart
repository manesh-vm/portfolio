import 'package:flutter/material.dart';

/// Brand palette for the web experience.
abstract final class AppColors {
  /// Dark navy page background.
  static const Color navy = Color(0xFF0A192F);

  /// Lighter navy used for cards, drawers and chips.
  static const Color lightNavy = Color(0xFF112240);

  /// Near-black navy used in gradients.
  static const Color darkNavy = Color(0xFF020C1B);

  /// Teal accent.
  static const Color accent = Color(0xFF64FFDA);

  /// Primary text (headings).
  static const Color lightestSlate = Color(0xFFCCD6F6);

  /// Bright heading text.
  static const Color white = Color(0xFFE6F1FF);

  /// Secondary / body text.
  static const Color slate = Color(0xFF8892B0);

  /// Translucent navy for sticky app bars.
  static const Color appBar = Color.fromRGBO(10, 25, 47, 0.95);
}
