import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

/// Rounded white card with a hairline outline and soft shadow. When [onTap] is
/// set it lifts on hover, scales on press and shows a faint accent glow.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(24),
    this.radius = WebStyle.cardRadius,
    this.color = WebColors.surface,
    this.gradient,
    this.clip = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;
  final Gradient? gradient;

  /// Clip the child to the rounded shape (for edge-to-edge images).
  final bool clip;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;
    final lifted = _hovered && interactive;
    final radius = BorderRadius.circular(widget.radius);

    Widget card = AnimatedContainer(
      duration: WebStyle.fast,
      curve: WebStyle.curve,
      transform: Matrix4.translationValues(0, lifted ? -4 : 0, 0),
      decoration: BoxDecoration(
        color: widget.gradient == null ? widget.color : null,
        gradient: widget.gradient,
        borderRadius: radius,
        border: Border.all(color: lifted ? WebColors.accent.withValues(alpha: 0.35) : WebColors.hairline),
        boxShadow: WebStyle.shadow(lifted: lifted),
      ),
      child: ClipRRect(
        borderRadius: radius,
        clipBehavior: widget.clip ? Clip.antiAlias : Clip.none,
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );

    if (!interactive) return card;

    card = AnimatedScale(scale: _pressed ? 0.985 : 1, duration: const Duration(milliseconds: 120), child: card);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: card,
      ),
    );
  }
}
