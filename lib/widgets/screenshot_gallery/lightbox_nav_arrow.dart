import 'package:flutter/material.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Large floating prev/next arrow in the screenshot lightbox.
class LightboxNavArrow extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const LightboxNavArrow({super.key, required this.icon, required this.onTap, required this.tooltip});

  @override
  State<LightboxNavArrow> createState() => LightboxNavArrowStateX();
}

class LightboxNavArrowStateX extends State<LightboxNavArrow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isHovered ? AppColors.accent.withValues(alpha: 0.2) : AppColors.lightNavy.withValues(alpha: 0.8),
              border: Border.all(
                color: _isHovered ? AppColors.accent : Colors.white.withValues(alpha: 0.2),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
            child: Icon(widget.icon, size: 28, color: _isHovered ? AppColors.accent : AppColors.lightestSlate),
          ),
        ),
      ),
    );
  }
}
