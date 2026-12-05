import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/photo_thumbnail_strip.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_app_bar.dart';
import 'package:share_plus/share_plus.dart';

/// Swipeable, zoomable full-screen photo viewer with share and delete.
class GalleryPhotoPreviewScreen extends ConsumerStatefulWidget {
  const GalleryPhotoPreviewScreen({super.key, required this.initialIndex});

  final int initialIndex;

  @override
  ConsumerState<GalleryPhotoPreviewScreen> createState() => _GalleryPhotoPreviewScreenState();
}

class _GalleryPhotoPreviewScreenState extends ConsumerState<GalleryPhotoPreviewScreen> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex);
  late int _currentIndex = widget.initialIndex;
  bool _showThumbs = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) =>
      _controller.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);

  void _share(List<String> photos) {
    SharePlus.instance.share(ShareParams(uri: Uri.parse(photos[_currentIndex])));
  }

  Future<void> _confirmDelete(List<String> photos) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete photo?'),
        content: const Text('This photo will be permanently deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) _delete(photos);
  }

  void _delete(List<String> photos) {
    final remaining = photos.length - 1;
    ref.read(capturedPhotosProvider.notifier).removeAt(_currentIndex);
    if (remaining == 0) {
      ref.read(mobileNavProvider.notifier).pop();
    } else if (_currentIndex >= remaining) {
      setState(() => _currentIndex = remaining - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = ref.watch(capturedPhotosProvider);
    if (photos.isEmpty) return const Scaffold();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PhotoViewGallery.builder(
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            scrollPhysics: const BouncingScrollPhysics(),
            itemCount: photos.length,
            pageController: _controller,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            builder: (context, index) => PhotoViewGalleryPageOptions(
              imageProvider: NetworkImage(photos[index]),
              initialScale: PhotoViewComputedScale.contained,
              minScale: PhotoViewComputedScale.contained * 0.8,
              maxScale: PhotoViewComputedScale.covered * 2.0,
              onTapUp: (context, details, value) => setState(() => _showThumbs = !_showThumbs),
              heroAttributes: PhotoViewHeroAttributes(tag: 'image$index'),
            ),
            loadingBuilder: (context, event) => const Center(
              child: SizedBox(width: 20.0, height: 20.0, child: CircularProgressIndicator(color: Colors.white)),
            ),
          ),
          MobileAppBar(onBack: ref.read(mobileNavProvider.notifier).pop, foregroundColor: Colors.white),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black54,
              padding: const .all(2),
              child: Column(
                mainAxisSize: .min,
                children: [
                  if (photos.length > 1)
                    // Tapping the photo slides/fades the strip away and collapses its height.
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      height: _showThumbs ? PhotoThumbnailStrip.height : 0,
                      child: ClipRect(
                        child: IgnorePointer(
                          ignoring: !_showThumbs,
                          child: AnimatedOpacity(
                            opacity: _showThumbs ? 1 : 0,
                            duration: const Duration(milliseconds: 250),
                            child: OverflowBox(
                              alignment: Alignment.topCenter,
                              minHeight: PhotoThumbnailStrip.height,
                              maxHeight: PhotoThumbnailStrip.height,
                              child: PhotoThumbnailStrip(photos: photos, currentIndex: _currentIndex, onSelect: _goTo),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: .spaceAround,
                    children: [
                      IconButton(
                        tooltip: 'Share',
                        visualDensity: .compact,
                        onPressed: () => _share(photos),
                        icon: const Icon(Icons.share_rounded, size: 18, color: Colors.white),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        visualDensity: .compact,
                        onPressed: () => _confirmDelete(photos),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
