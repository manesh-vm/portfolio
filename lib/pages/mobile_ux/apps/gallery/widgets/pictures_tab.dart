import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_photo_preview_screen.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/photo_sections_sliver.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';

/// Every photo (wallpaper included), grouped by day, newest first.
class PicturesTab extends ConsumerWidget {
  const PicturesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(galleryPhotosProvider);
    final meta = ref.watch(photoMetaProvider);

    return CustomScrollView(
      slivers: [
        PhotoSectionsSliver(
          photos: photos,
          sections: groupPhotosByDay(photos, meta),
          onOpen: (index) => ref
              .read(mobileNavProvider.notifier)
              .push(
                GalleryPhotoPreviewScreen(initialIndex: photos.length - 1 - index, sequence: photos.reversed.toList()),
              ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
