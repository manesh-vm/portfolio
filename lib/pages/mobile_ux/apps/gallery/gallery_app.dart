import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_photo_list_screen.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/network_photo.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_app_bar.dart';

/// Gallery home: a single "Camera" album, or an empty state.
class GalleryApp extends ConsumerWidget {
  const GalleryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(capturedPhotosProvider);

    return Scaffold(
      body: Column(
        children: [
          MobileAppBar(title: photos.isNotEmpty ? 'All Albums' : 'Gallery'),
          if (photos.isEmpty)
            const Expanded(child: _EmptyGallery())
          else
            Padding(
              padding: const .symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _AlbumTile(
                      title: 'Camera',
                      coverUrl: photos.last,
                      onTap: () =>
                          ref.read(mobileNavProvider.notifier).push(const GalleryPhotoListScreen(title: 'Camera')),
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyGallery extends StatelessWidget {
  const _EmptyGallery();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: .min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
            child: const Icon(Icons.photo_library_outlined, size: 40, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          const Text('No photos yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          const Text('Take some pictures with the Camera app', style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile({required this.title, required this.coverUrl, required this.onTap});

  final String title;
  final String coverUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            children: [
              Positioned.fill(
                child: NetworkPhoto(url: coverUrl, semanticLabel: '$title album'),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(title, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
