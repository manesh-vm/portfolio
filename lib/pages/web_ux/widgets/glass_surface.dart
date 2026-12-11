import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

/// Frosted-glass surface: heavy blur, a neutral translucent white sheen, a bright top-edge highlight and a soft shadow.
class GlassSurface extends StatelessWidget {
  const GlassSurface({super.key, required this.child, this.radius = WebStyle.pillRadius, this.padding});

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF312E81).withValues(alpha: 0.14),
            blurRadius: 40,
            offset: const Offset(0, 14),
          ),
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 1)),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28, tileMode: TileMode.mirror),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: shape,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white.withValues(alpha: 0.44), Colors.white.withValues(alpha: 0.2)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.75), width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
