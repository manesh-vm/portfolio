import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

/// Pill button that toggles between the web and simulated-mobile views.
///
/// Shares a [Hero] tag so the button morphs across the route transition.
class ViewModeButton extends StatelessWidget {
  const ViewModeButton({super.key, required this.label, required this.onPressed, this.compact = false});

  final String label;
  final VoidCallback onPressed;

  /// Slightly smaller chip for phone-width app bars.
  final bool compact;

  static const String heroTag = 'mobile_view_button';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      child: Material(
        color: WebColors.ink,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18, vertical: compact ? 9 : 11),
            child: Text(
              label,
              style: WebStyle.mono(size: compact ? 12 : 13, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
