import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WebTheme extends StatelessWidget {
  const WebTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF64FFDA), // Teal accent
        scaffoldBackgroundColor: const Color(0xFF0A192F), // Dark Navy
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF64FFDA),
          secondary: Color(0xFF112240), // Light Navy
          surface: Color(0xFF112240),
        ),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
          displayLarge: GoogleFonts.calistoga(
            fontSize: 64,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFCCD6F6),
          ),
          displayMedium: GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.bold, color: const Color(0xFFCCD6F6)),
          titleLarge: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: const Color(0xFFE6F1FF)),
          bodyLarge: GoogleFonts.inter(fontSize: 18, color: const Color(0xFF8892B0), height: 1.6),
          bodyMedium: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF8892B0), height: 1.6),
        ),
      ),
      child: child,
    );
  }
}
