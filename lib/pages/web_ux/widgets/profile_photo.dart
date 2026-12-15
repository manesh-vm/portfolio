import 'package:flutter/material.dart';
import 'package:portfolio/widgets/loading_image.dart';
import 'package:portfolio/theme/web_style.dart';

/// Rounded-square (squircle) profile photo sized to
/// [size] logical pixels and always square.
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({super.key, required this.size, required this.semanticLabel});

  final double size;
  final String semanticLabel;

  static const String asset = 'assets/images/profile_image.png';

  @override
  Widget build(BuildContext context) {
    final shape = ContinuousRectangleBorder(borderRadius: BorderRadius.circular(size * 0.4));

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: size, maxHeight: size),
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: ContinuousRectangleBorder(
              borderRadius: BorderRadius.circular(size * 0.4),
              side: BorderSide(color: WebColors.ink.withValues(alpha: 0.14), width: 2),
            ),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: shape),
            child: ColoredBox(
              color: Colors.white,
              // Slight zoom so the thin white edge along the bottom of the source
              // photo falls outside the clip.
              child: Transform.scale(
                scale: 1.06,
                child: LoadingImage(
                  asset,
                  fit: BoxFit.cover,
                  cacheWidth: (size * 1.06 * MediaQuery.devicePixelRatioOf(context)).round(),
                  semanticLabel: semanticLabel,
                  errorBuilder: (_, _, _) => const Center(child: Icon(Icons.person, color: WebColors.muted, size: 48)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
