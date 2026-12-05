import 'package:flutter/material.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Row of small thumbnails under the lightbox; highlights the current image.
class ViewerThumbnailStrip extends StatelessWidget {
  const ViewerThumbnailStrip({
    super.key,
    required this.screenshots,
    required this.currentIndex,
    required this.isMobile,
    required this.onSelect,
  });

  final List<String> screenshots;
  final int currentIndex;
  final bool isMobile;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final width = isMobile ? 38.0 : 48.0;
    final cacheWidth = (width * MediaQuery.devicePixelRatioOf(context)).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int index = 0; index < screenshots.length; index++)
              Semantics(
                button: true,
                selected: index == currentIndex,
                label: 'Show screenshot ${index + 1}',
                child: GestureDetector(
                  onTap: () => onSelect(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.all(2),
                    height: isMobile ? 46 : 56,
                    width: width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: index == currentIndex ? AppColors.accent : Colors.white.withValues(alpha: 0.15),
                        width: index == currentIndex ? 2 : 1,
                      ),
                      color: AppColors.lightNavy,
                    ),
                    child: Opacity(
                      opacity: index == currentIndex ? 1.0 : 0.45,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          screenshots[index],
                          fit: BoxFit.cover,
                          cacheWidth: cacheWidth,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
