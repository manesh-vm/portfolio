import 'package:flutter/material.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Circular profile photo with a subtle accent ring, sized to [size] logical pixels.
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({super.key, required this.size, required this.semanticLabel});

  final double size;
  final String semanticLabel;

  static const String asset = 'assets/images/profile_image.png';

  @override
  Widget build(BuildContext context) {
    // Up to [size], but shrink with the available width and always stay square,
    // so the circle never stretches into an oval in a narrow column.
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: size, maxHeight: size),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.35), width: 2),
          ),
          child: ClipOval(
            // Slight zoom so the thin white edge along the bottom of the source photo
            // falls outside the circle.
            child: Transform.scale(
              scale: 1.06,
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                // Decode at display size rather than the full-resolution source.
                cacheWidth: (size * 1.06 * MediaQuery.devicePixelRatioOf(context)).round(),
                semanticLabel: semanticLabel,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.lightNavy,
                  child: Center(child: Icon(Icons.person, color: AppColors.slate, size: 48)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
