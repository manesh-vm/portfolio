import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_selection_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/network_photo.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/gallery_top_bar.dart';

/// Photos grouped under day headings, four to a row with hairline gaps (as in
/// Samsung Gallery). Tapping opens a photo; long press starts selection mode,
/// where taps toggle the round check mark on each tile.
class PhotoSectionsSliver extends ConsumerWidget {
  const PhotoSectionsSliver({super.key, required this.photos, required this.sections, required this.onOpen});

  /// The photos [sections] point into.
  final List<String> photos;
  final List<PhotoDaySection> sections;

  /// Called with the photo's index in [photos].
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meta = ref.watch(photoMetaProvider);
    final selection = ref.watch(gallerySelectionProvider);
    final selecting = ref.watch(gallerySelectModeProvider);

    return SliverToBoxAdapter(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tile = (constraints.maxWidth - _sidePadding * 2 - _gap * 3) / 4;
          final headers = <Widget>[];
          final tiles = <Widget>[];
          var y = 0.0;
          for (var s = 0; s < sections.length; s++) {
            final section = sections[s];
            // A section without a label (an album's flat grid) has no heading.
            if (section.label.isNotEmpty) {
              final height = (s == 0 ? 6.0 : 20.0) + _headerContent + 10;
              headers.add(
                _slot(
                  key: ValueKey('day-${section.label}'),
                  left: 0,
                  top: y,
                  width: constraints.maxWidth,
                  height: height,
                  child: _DayHeader(section: section, photos: photos, first: s == 0),
                ),
              );
              y += height;
            }
            for (var i = 0; i < section.indexes.length; i++) {
              final index = section.indexes[i];
              if (index >= photos.length) continue;
              final url = photos[index];
              tiles.add(
                _slot(
                  key: ValueKey(url),
                  left: _sidePadding + (i % 4) * (tile + _gap),
                  top: y + (i ~/ 4) * (tile + _gap),
                  width: tile,
                  height: tile,
                  child: _PhotoTile(
                    url: url,
                    index: index,
                    favorite: meta[url]?.favorite ?? false,
                    selecting: selecting,
                    selected: selection.contains(url),
                    onTap: () {
                      final notifier = ref.read(gallerySelectionProvider.notifier);
                      selecting ? notifier.toggle(url) : onOpen(index);
                    },
                    onLongPress: () => ref.read(gallerySelectionProvider.notifier).select(url),
                    onExpand: () => onOpen(index),
                  ),
                ),
              );
            }
            final rows = (section.indexes.length / 4).ceil();
            y += rows == 0 ? 0 : rows * tile + (rows - 1) * _gap;
          }
          // Every tile is placed by its position, so when photos are removed the rest slide into the gap.
          return SizedBox(
            height: y,
            child: Stack(children: [...headers, ...tiles]),
          );
        },
      ),
    );
  }

  static const double _sidePadding = 10;
  static const double _gap = 1.5;
  static const double _headerContent = 22;

  static Widget _slot({
    required Key key,
    required double left,
    required double top,
    required double width,
    required double height,
    required Widget child,
  }) {
    return AnimatedPositioned(
      key: key,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
      left: left,
      top: top,
      width: width,
      height: height,
      child: child,
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.url,
    required this.index,
    required this.favorite,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onExpand,
  });

  final String url;
  final int index;
  final bool favorite;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// Opens the photo while in selection mode (the corner button).
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Photo ${index + 1}',
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetworkPhoto(url: url),
            if (selected) const ColoredBox(color: Color(0x33000000)),
            if (favorite && !selecting)
              const Positioned(
                right: 5,
                top: 5,
                child: Icon(Icons.favorite_rounded, size: 16, color: GalleryColors.favorite),
              ),
            if (selecting) Positioned(left: 7, top: 7, child: CheckCircle(checked: selected, overPhoto: true)),
            if (selecting)
              Positioned(
                right: 6,
                bottom: 6,
                child: Semantics(
                  button: true,
                  label: 'Open photo ${index + 1}',
                  child: GestureDetector(
                    onTap: onExpand,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0x66000000),
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(3),
                        child: Icon(Icons.open_in_full_rounded, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Day heading. In selection mode a check circle appears before it that picks the whole day.
class _DayHeader extends ConsumerWidget {
  const _DayHeader({required this.section, required this.photos, required this.first});

  final PhotoDaySection section;
  final List<String> photos;
  final bool first;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selecting = ref.watch(gallerySelectModeProvider);
    final selection = ref.watch(gallerySelectionProvider);
    final urls = [
      for (final i in section.indexes)
        if (i < photos.length) photos[i],
    ];
    final allChecked = urls.isNotEmpty && urls.every(selection.contains);
    final label = Text(
      section.label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: GalleryColors.ink),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(selecting ? 0 : 13, first ? 6 : 20, 14, 10),
      child: selecting
          ? Semantics(
              button: true,
              label: '${allChecked ? 'Deselect' : 'Select'} ${section.label}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref.read(gallerySelectionProvider.notifier).setMany(urls, selected: !allChecked),
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      const SizedBox(width: 23),
                      CheckCircle(checked: allChecked, size: 22),
                      const SizedBox(width: 29),
                      label,
                    ],
                  ),
                ),
              ),
            )
          : label,
    );
  }
}
