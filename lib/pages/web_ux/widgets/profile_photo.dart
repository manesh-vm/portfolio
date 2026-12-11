import 'package:flutter/material.dart';
import 'package:portfolio/widgets/loading_image.dart';
import 'package:portfolio/theme/web_style.dart';

/// Rounded-square (squircle) profile photo with a soft gradient ring, sized to
/// [size] logical pixels and always square.
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({super.key, required this.size, required this.semanticLabel});

  final double size;
  final String semanticLabel;

  static const String asset = 'assets/images/profile_image.png';

  @override
  Widget build(BuildContext context) {
    final outer = ContinuousRectangleBorder(borderRadius: BorderRadius.circular(size * 0.4));
    final inner = ContinuousRectangleBorder(borderRadius: BorderRadius.circular(size * 0.36));

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: size, maxHeight: size),
      child: AspectRatio(
        aspectRatio: 1,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: outer,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [WebColors.accent, WebColors.mint, WebColors.peach],
            ),
            shadows: [
              BoxShadow(color: WebColors.accent.withValues(alpha: 0.25), blurRadius: 48, offset: const Offset(0, 20)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: inner),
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
                    errorBuilder: (_, _, _) =>
                        const Center(child: Icon(Icons.person, color: WebColors.muted, size: 48)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
