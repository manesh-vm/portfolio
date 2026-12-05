import 'package:flutter/material.dart';
import 'package:portfolio/theme/app_colors.dart';

/// App Store styled individual screenshot thumbnail.
class ScreenshotThumbnail extends StatefulWidget {
  final String screenshotPath;
  final double height;
  final VoidCallback onTap;
  final String? semanticLabel;

  const ScreenshotThumbnail({
    super.key,
    required this.screenshotPath,
    required this.height,
    required this.onTap,
    this.semanticLabel,
  });

  @override
  State<ScreenshotThumbnail> createState() => ScreenshotThumbnailStateX();
}

class ScreenshotThumbnailStateX extends State<ScreenshotThumbnail> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.lightNavy,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered ? AppColors.accent.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.12),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovered ? 0.5 : 0.35),
                blurRadius: _isHovered ? 18 : 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14.5),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                AnimatedScale(
                  scale: _isHovered ? 1.05 : 1.0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: Image.asset(
                    widget.screenshotPath,
                    height: widget.height,
                    // Decode at display size (x DPR, with headroom for the hover zoom)
                    // instead of the full-resolution screenshot.
                    cacheHeight: (widget.height * MediaQuery.devicePixelRatioOf(context) * 1.1).round(),
                    fit: BoxFit.contain,
                    semanticLabel: widget.semanticLabel,
                    frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                      if (wasSynchronouslyLoaded || frame != null) {
                        return child;
                      }
                      return Container(
                        width: widget.height * 0.6,
                        height: widget.height,
                        color: AppColors.lightNavy,
                        child: const Center(child: Icon(Icons.image_outlined, color: Colors.white24, size: 28)),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: widget.height * 0.6,
                        height: widget.height,
                        color: AppColors.lightNavy,
                        child: const Center(child: Icon(Icons.broken_image, color: Colors.white38)),
                      );
                    },
                  ),
                ),

                // Hover expand overlay
                Positioned.fill(
                  child: AnimatedOpacity(
                    opacity: _isHovered ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.25),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.navy.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.accent),
                          ),
                          child: const Icon(Icons.fullscreen_rounded, color: AppColors.accent, size: 26),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
