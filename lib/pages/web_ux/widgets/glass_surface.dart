import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

/// Frosted-glass surface: heavy blur, a neutral translucent white sheen, a bright top-edge highlight and a soft shadow.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = WebStyle.pillRadius,
    this.padding,
    this.fill = 1,
    this.bordered = true,
    this.clearInterior = false,
    this.blur = 28,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Multiplies the white fill opacity: below 1 is clearer glass, above 1 is milkier.
  final double fill;

  /// Whether to draw the bright edge outline.
  final bool bordered;

  /// Paints the drop shadow only outside the shape. Otherwise the shadow shows
  /// through the translucent fill as a grey tint.
  final bool clearInterior;

  /// Blur sigma. Smaller values keep dark neighbours (such as the phone's system
  /// bar) from bleeding into the glass as grey.
  final double blur;

  static List<BoxShadow> get _shadows => [
    BoxShadow(color: const Color(0xFF312E81).withValues(alpha: 0.14), blurRadius: 40, offset: const Offset(0, 14)),
    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 1)),
  ];

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final glass = ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.mirror),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: (0.44 * fill).clamp(0, 1)),
                Colors.white.withValues(alpha: (0.2 * fill).clamp(0, 1)),
              ],
            ),
            border: bordered ? Border.all(color: Colors.white.withValues(alpha: 0.75), width: 1.2) : null,
          ),
          child: child,
        ),
      ),
    );

    if (!clearInterior) {
      return DecoratedBox(
        decoration: BoxDecoration(borderRadius: shape, boxShadow: _shadows),
        child: glass,
      );
    }

    // Shadow in its own layer, clipped to everything outside the pill, so it
    // never tints the see-through glass.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: ClipPath(
            clipper: _OutsideClipper(radius),
            child: DecoratedBox(
              decoration: BoxDecoration(borderRadius: shape, boxShadow: _shadows),
            ),
          ),
        ),
        glass,
      ],
    );
  }
}

/// Everything except the rounded rectangle of the widget's own size.
class _OutsideClipper extends CustomClipper<Path> {
  const _OutsideClipper(this.radius);

  final double radius;

  @override
  Path getClip(Size size) {
    final inner = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    final outer = Path()..addRect((Offset.zero & size).inflate(200));
    return Path.combine(PathOperation.difference, outer, inner);
  }

  @override
  bool shouldReclip(_OutsideClipper old) => old.radius != radius;
}
