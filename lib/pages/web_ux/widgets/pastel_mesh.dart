import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

/// Fixed pastel gradient blobs behind the page (static, no per-frame blur).
class PastelMesh extends StatelessWidget {
  const PastelMesh({super.key});

  @override
  Widget build(BuildContext context) {
    Widget blob(Alignment alignment, Color color, double radius) => Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Container(
          width: radius * 2,
          height: radius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [color.withValues(alpha: 0.30), color.withValues(alpha: 0)]),
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: ClipRect(
        child: Stack(
          children: [
            blob(const Alignment(-1.1, -1.0), WebColors.accent, 420),
            blob(const Alignment(1.15, -0.4), WebColors.mint, 360),
            blob(const Alignment(-0.6, 1.2), WebColors.peach, 380),
          ],
        ),
      ),
    );
  }
}
