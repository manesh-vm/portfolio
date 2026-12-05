import 'package:flutter/material.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Circular chevron button that scrolls the screenshot strip.
class ScrollNavButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final String tooltip;

  const ScrollNavButton({
    super.key,
    required this.icon,
    required this.enabled,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: enabled ? onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: enabled ? AppColors.lightNavy : Colors.white.withValues(alpha: 0.03),
              border: Border.all(color: enabled ? Colors.white.withValues(alpha: 0.15) : Colors.transparent),
            ),
            child: Icon(icon, size: 20, color: enabled ? AppColors.lightestSlate : Colors.white24),
          ),
        ),
      ),
    );
  }
}
