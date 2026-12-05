import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Outlined button that toggles between the web and simulated-mobile views.
///
/// Shares a [Hero] tag so the button morphs across the route transition.
class ViewModeButton extends StatelessWidget {
  const ViewModeButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  static const String heroTag = 'mobile_view_button';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lightestSlate,
          side: const BorderSide(color: Colors.white12, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(fontSize: 14),
        ),
        child: Text(label, style: GoogleFonts.firaCode(fontSize: 14, color: AppColors.lightestSlate)),
      ),
    );
  }
}
