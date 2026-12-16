import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_selection_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/albums_tab.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/gallery_top_bar.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/gallery_tab_bar.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/pictures_tab.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/selection_action_bar.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/utils/status_bar_style.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';

/// Gallery home in the style of Samsung One UI: Pictures (grouped by day) and
/// Albums tabs, with a large collapsing title and a selection mode.
class GalleryApp extends ConsumerStatefulWidget {
  const GalleryApp({super.key, this.initialTab = 1});

  /// 0 is Pictures, 1 is Albums, which is where the Gallery opens.
  final int initialTab;

  @override
  ConsumerState<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends ConsumerState<GalleryApp> {
  late int _tab = widget.initialTab;

  @override
  void initState() {
    super.initState();
    claimStatusIcons(this, dark: true);
    ref.read(gallerySelectionProvider.notifier).clear();
    // Back leaves selection mode first, then the Gallery.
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

  void _selectTab(int index) {
    ref.read(gallerySelectionProvider.notifier).clear();
    setState(() => _tab = index);
  }

  @override
  Widget build(BuildContext context) {
    final selecting = ref.watch(gallerySelectModeProvider);
    final photos = ref.watch(galleryPhotosProvider);
    // What the "All" check picks on the Albums tab: every album that is listed.
    final albumKeys = [
      for (final album in GalleryAlbum.values)
        if (ref.watch(albumPhotosProvider(album)).isNotEmpty) album.name,
    ];

    // Both tabs stay mounted so each keeps its own scroll position.
    return Scaffold(
      backgroundColor: GalleryColors.background,
      body: Column(
        children: [
          GalleryTopBar(visibleUrls: _tab == 0 ? photos : albumKeys),
          Expanded(
            child: IndexedStack(index: _tab, children: const [PicturesTab(), AlbumsTab()]),
          ),
        ],
      ),
      bottomNavigationBar: selecting
          ? (_tab == 0 ? const SelectionActionBar() : const AlbumSelectionActionBar())
          : GalleryTabBar(selectedIndex: _tab, onSelected: _selectTab),
    );
  }
}
