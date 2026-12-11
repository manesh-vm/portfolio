import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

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
              color: enabled ? Colors.white : Colors.transparent,
              border: Border.all(color: enabled ? WebColors.hairline : Colors.transparent),
              boxShadow: enabled ? WebStyle.shadow() : null,
            ),
            child: Icon(icon, size: 20, color: enabled ? WebColors.ink : WebColors.muted.withValues(alpha: 0.4)),
          ),
        ),
      ),
    );
  }
}
