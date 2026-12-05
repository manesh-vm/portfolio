import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_photo_preview_screen.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/network_photo.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_app_bar.dart';

/// Grid of every photo in an album.
class GalleryPhotoListScreen extends ConsumerWidget {
  const GalleryPhotoListScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(capturedPhotosProvider);
    final nav = ref.read(mobileNavProvider.notifier);

    return Scaffold(
      body: Column(
        children: [
          MobileAppBar(title: title, onBack: nav.pop),
          Expanded(
            child: photos.isEmpty
                ? const Center(
                    child: Text('No photos yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  )
                : Padding(
                    padding: const .symmetric(horizontal: 16, vertical: 8),
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 1,
                        mainAxisSpacing: 1,
                      ),
                      itemCount: photos.length,
                      itemBuilder: (context, index) => GestureDetector(
                        onTap: () => nav.push(GalleryPhotoPreviewScreen(initialIndex: index)),
                        child: NetworkPhoto(url: photos[index], semanticLabel: 'Photo ${index + 1}'),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
