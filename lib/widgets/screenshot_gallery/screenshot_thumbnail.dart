import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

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
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _isHovered ? WebColors.accent.withValues(alpha: 0.6) : WebColors.hairline,
              width: 1.5,
            ),
            boxShadow: WebStyle.shadow(lifted: _isHovered),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22.5),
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
                        color: WebColors.surfaceTint,
                        child: const Center(child: Icon(Icons.image_outlined, color: WebColors.muted, size: 28)),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: widget.height * 0.6,
                        height: widget.height,
                        color: WebColors.surfaceTint,
                        child: const Center(child: Icon(Icons.broken_image, color: WebColors.muted)),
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
                      color: WebColors.ink.withValues(alpha: 0.12),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: WebStyle.shadow(lifted: true),
                          ),
                          child: const Icon(Icons.fullscreen_rounded, color: WebColors.accent, size: 26),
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
