import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/theme/web_style.dart';

/// Light theme scoped to the web experience (home and project pages).
class WebTheme extends StatelessWidget {
  const WebTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.light();
    final scheme = ColorScheme.fromSeed(
      seedColor: WebColors.accent,
      brightness: Brightness.light,
    ).copyWith(primary: WebColors.accent, surface: WebColors.surface, onSurface: WebColors.ink);

    return Theme(
      data: base.copyWith(
        primaryColor: WebColors.accent,
        scaffoldBackgroundColor: WebColors.background,
        colorScheme: scheme,
        textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
          displayLarge: WebStyle.display(size: 72),
          displayMedium: WebStyle.display(size: 48),
          titleLarge: WebStyle.display(size: 22, weight: FontWeight.w600),
          titleMedium: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: WebColors.ink),
          bodyLarge: GoogleFonts.inter(fontSize: 18, color: WebColors.body, height: 1.6),
          bodyMedium: GoogleFonts.inter(fontSize: 16, color: WebColors.body, height: 1.6),
          bodySmall: GoogleFonts.inter(fontSize: 13, color: WebColors.body, height: 1.4),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            foregroundColor: WebColors.accentDark,
            backgroundColor: WebColors.surfaceTint,
            shape: const StadiumBorder(),
            textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: WebColors.ink,
            side: const BorderSide(color: WebColors.hairline, width: 1.5),
            backgroundColor: WebColors.surface,
            shape: const StadiumBorder(),
          ),
        ),
        dividerColor: WebColors.hairline,
      ),
      child: child,
    );
  }
}
