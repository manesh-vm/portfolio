import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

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
              color: _isHovered ? WebColors.surfaceTint : Colors.white,
              border: Border.all(color: _isHovered ? WebColors.accent.withValues(alpha: 0.5) : WebColors.hairline),
              boxShadow: WebStyle.shadow(lifted: _isHovered),
            ),
            child: Icon(widget.icon, size: 28, color: _isHovered ? WebColors.accent : WebColors.ink),
          ),
        ),
      ),
    );
  }
}
