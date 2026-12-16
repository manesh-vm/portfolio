import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_photo_preview_screen.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_selection_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/gallery_top_bar.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/photo_sections_sliver.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/selection_action_bar.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/utils/status_bar_style.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';

/// Photos of one album, grouped by day, with a back arrow.
class GalleryPhotoListScreen extends ConsumerStatefulWidget {
  const GalleryPhotoListScreen({super.key, required this.album});

  final GalleryAlbum album;

  @override
  ConsumerState<GalleryPhotoListScreen> createState() => _GalleryPhotoListScreenState();
}

class _GalleryPhotoListScreenState extends ConsumerState<GalleryPhotoListScreen> {
  @override
  void initState() {
    super.initState();
    claimStatusIcons(this, dark: true);
    ref.read(gallerySelectionProvider.notifier).clear();
    // Back leaves selection mode first, then the album.
    ref.read(mobileNavProvider.notifier).setOnBackFor(widget, () {
      if (ref.read(gallerySelectModeProvider)) {
        ref.read(gallerySelectionProvider.notifier).clear();
        return false;
      }
      return true;
    });
  }

  @override
  void dispose() {
    releaseStatusIcons(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selecting = ref.watch(gallerySelectModeProvider);
    final nav = ref.read(mobileNavProvider.notifier);
    final albumUrls = ref.watch(albumPhotosProvider(widget.album));

    return Scaffold(
      backgroundColor: GalleryColors.background,
      body: Column(
        children: [
          GalleryTopBar(
            onBack: nav.pop,
            title: widget.album.title,
            subtitle: '${albumUrls.length} ${albumUrls.length == 1 ? 'image' : 'images'}',
            visibleUrls: albumUrls,
          ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 4)),
                if (albumUrls.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text('No pictures here', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                    ),
                  )
                else
                  PhotoSectionsSliver(
                    photos: albumUrls,
                    // An album is one flat grid (no day headings), newest first.
                    sections: [
                      PhotoDaySection(label: '', indexes: [for (var i = albumUrls.length - 1; i >= 0; i--) i]),
                    ],
                    onOpen: (index) => nav.push(
                      GalleryPhotoPreviewScreen(
                        initialIndex: albumUrls.length - 1 - index,
                        sequence: albumUrls.reversed.toList(),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: selecting ? const SelectionActionBar() : null,
    );
  }
}
