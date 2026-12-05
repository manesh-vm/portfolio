import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/network_photo.dart';
import 'package:portfolio/theme/app_colors.dart';

/// Horizontally scrollable thumbnails for the photo preview.
///
/// The selected thumbnail is highlighted and always scrolled to the center.
class PhotoThumbnailStrip extends StatefulWidget {
  const PhotoThumbnailStrip({super.key, required this.photos, required this.currentIndex, required this.onSelect});

  final List<String> photos;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// Total height the strip needs (selected thumbnail is scaled up slightly).
  static const double height = 72;

  static const double _thumbWidth = 44;
  static const double _thumbHeight = 56;
  static const double _gap = 8;
  static const double _extent = _thumbWidth + _gap;

  @override
  State<PhotoThumbnailStrip> createState() => _PhotoThumbnailStripState();
}

class _PhotoThumbnailStripState extends State<PhotoThumbnailStrip> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerSelected(animate: false));
  }

  @override
  void didUpdateWidget(PhotoThumbnailStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex || oldWidget.photos.length != widget.photos.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _centerSelected());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Items are fixed-extent and the list is padded by half the viewport on each
  /// side, so index * extent is exactly the offset that centers that item.
  void _centerSelected({bool animate = true}) {
    if (!mounted || !_controller.hasClients) return;
    final target = (widget.currentIndex * PhotoThumbnailStrip._extent).clamp(0.0, _controller.position.maxScrollExtent);
    if (animate) {
      _controller.animateTo(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOutCubic);
    } else {
      _controller.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sidePadding = (constraints.maxWidth - PhotoThumbnailStrip._extent) / 2;
        return SizedBox(
          height: PhotoThumbnailStrip.height,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            itemExtent: PhotoThumbnailStrip._extent,
            padding: EdgeInsets.symmetric(horizontal: sidePadding < 0 ? 0 : sidePadding),
            itemCount: widget.photos.length,
            itemBuilder: (context, index) {
              final selected = index == widget.currentIndex;
              return Semantics(
                button: true,
                selected: selected,
                label: 'Show photo ${index + 1}',
                child: GestureDetector(
                  onTap: () => widget.onSelect(index),
                  child: Center(
                    child: AnimatedScale(
                      scale: selected ? 1.08 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: PhotoThumbnailStrip._thumbWidth,
                        height: PhotoThumbnailStrip._thumbHeight,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected ? AppColors.accent : Colors.white.withValues(alpha: 0.15),
                            width: selected ? 2 : 1,
                          ),
                          color: AppColors.lightNavy,
                        ),
                        child: AnimatedOpacity(
                          opacity: selected ? 1.0 : 0.5,
                          duration: const Duration(milliseconds: 200),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: NetworkPhoto(url: widget.photos[index]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
