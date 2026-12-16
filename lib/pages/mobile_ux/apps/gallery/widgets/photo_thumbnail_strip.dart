import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/network_photo.dart';

/// Horizontally scrollable thumbnails for the photo preview.
///
/// The selected thumbnail is highlighted and always scrolled to the center.
class PhotoThumbnailStrip extends StatefulWidget {
  const PhotoThumbnailStrip({
    super.key,
    required this.photos,
    required this.currentIndex,
    required this.onSelect,
    this.onScrollSelect,
  });

  final List<String> photos;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// Called while the strip is dragged, with the thumbnail that is at the center.
  final ValueChanged<int>? onScrollSelect;

  /// Total height the strip needs (selected thumbnail is scaled up slightly).
  static const double height = 60;

  static const double _thumbWidth = 30;
  static const double _thumbHeight = 40;
  static const double _selectedWidth = 38;
  static const double _selectedHeight = 50;
  static const double _extent = 42;

  @override
  State<PhotoThumbnailStrip> createState() => _PhotoThumbnailStripState();
}

class _PhotoThumbnailStripState extends State<PhotoThumbnailStrip> {
  final ScrollController _controller = ScrollController();
  bool _userScrolling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerSelected(animate: false));
  }

  @override
  void didUpdateWidget(PhotoThumbnailStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_userScrolling &&
        (oldWidget.currentIndex != widget.currentIndex || oldWidget.photos.length != widget.photos.length)) {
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

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _userScrolling = true;
    } else if (n is ScrollUpdateNotification && _userScrolling) {
      final count = widget.photos.length;
      final index = (n.metrics.pixels / PhotoThumbnailStrip._extent).round().clamp(0, count - 1);
      if (index != widget.currentIndex) widget.onScrollSelect?.call(index);
    } else if (n is ScrollEndNotification && _userScrolling) {
      _userScrolling = false;
      // Settle the chosen thumbnail exactly in the middle.
      WidgetsBinding.instance.addPostFrameCallback((_) => _centerSelected());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sidePadding = (constraints.maxWidth - PhotoThumbnailStrip._extent) / 2;
        return SizedBox(
          height: PhotoThumbnailStrip.height,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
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
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: selected ? PhotoThumbnailStrip._selectedWidth : PhotoThumbnailStrip._thumbWidth,
                        height: selected ? PhotoThumbnailStrip._selectedHeight : PhotoThumbnailStrip._thumbHeight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: GalleryColors.placeholder,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: NetworkPhoto(url: widget.photos[index]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
