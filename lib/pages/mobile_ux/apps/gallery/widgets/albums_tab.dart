import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_photo_list_screen.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_selection_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/gallery_top_bar.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/network_photo.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';

/// "All albums": three columns of very round covers with the name and count below.
class AlbumsTab extends ConsumerWidget {
  const AlbumsTab({super.key});

  static const double _sidePadding = 11;
  static const double _gap = 7;
  static const double _rowGap = 18;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.read(mobileNavProvider.notifier);
    final selecting = ref.watch(gallerySelectModeProvider);
    final selection = ref.watch(gallerySelectionProvider);
    final picks = ref.read(gallerySelectionProvider.notifier);

    // In selection mode a tap picks the album instead of opening it.
    void open(GalleryAlbum album) {
      if (selecting) {
        picks.toggle(album.name);
      } else {
        nav.push(GalleryPhotoListScreen(album: album), keepAlive: true);
      }
    }

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: GalleryHeading('All albums')),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(_sidePadding, 12, _sidePadding, 24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tileWidth = (constraints.maxWidth - _gap * 2) / 3;
                // Cover, name and count.
                final tileHeight = tileWidth + 60;
                final rowExtent = tileHeight + _rowGap;
                // An album with no photos is not listed (for example Favorites before anything is liked).
                final visible = [
                  for (final album in GalleryAlbum.values)
                    if (ref.watch(albumPhotosProvider(album)).isNotEmpty) album,
                ];
                final rows = (visible.length / 3).ceil();
                // Tiles are placed by index, so when one goes away the rest glide into the gap.
                return SizedBox(
                  height: rows == 0 ? 0 : rows * rowExtent - _rowGap,
                  child: Stack(
                    children: [
                      for (var i = 0; i < visible.length; i++)
                        AnimatedPositioned(
                          key: ValueKey(visible[i]),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOutCubic,
                          left: (i % 3) * (tileWidth + _gap),
                          top: (i ~/ 3) * rowExtent,
                          width: tileWidth,
                          height: tileHeight,
                          child: _AlbumTile(
                            width: tileWidth,
                            album: visible[i],
                            selecting: selecting,
                            selected: selection.contains(visible[i].name),
                            onTap: () => open(visible[i]),
                            onLongPress: () => picks.select(visible[i].name),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Screen heading such as "All albums" or an album's name, under the top bar.
class GalleryHeading extends StatelessWidget {
  const GalleryHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: GalleryColors.ink),
      ),
    );
  }
}

class _AlbumTile extends ConsumerWidget {
  const _AlbumTile({
    required this.width,
    required this.album,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final double width;
  final GalleryAlbum album;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(albumPhotosProvider(album));
    // An album with no photos is not listed (for example Favorites before anything is liked).
    if (photos.isEmpty) return const SizedBox.shrink();
    final title = album.title;
    final count = photos.length;
    final coverUrl = photos.last;
    final badge = switch (album) {
      GalleryAlbum.camera => Icons.photo_camera,
      GalleryAlbum.favorites => Icons.favorite,
      _ => null,
    };
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: '$title album, $count ${count == 1 ? 'photo' : 'photos'}',
        child: GestureDetector(
          onTap: onTap,
          onLongPress: onLongPress,
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipPath(
                    clipper: ShapeBorderClipper(
                      shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(52)),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(
                          color: GalleryColors.placeholder,
                          child: NetworkPhoto(url: coverUrl),
                        ),
                        if (selecting)
                          Positioned(left: 10, top: 10, child: CheckCircle(checked: selected, overPhoto: true)),
                        if (badge != null)
                          Positioned(
                            left: 10,
                            bottom: 10,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(badge, size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, color: GalleryColors.ink),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 6, top: 2),
                  child: Text('$count', style: const TextStyle(fontSize: 13, color: GalleryColors.secondary)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
