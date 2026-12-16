import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_selection_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/share_photo.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/delete_confirmation.dart';

/// Bottom bar shown in selection mode: Share and Delete for the chosen photos.
class SelectionActionBar extends ConsumerWidget {
  const SelectionActionBar({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, List<String> deletable) async {
    if (!await confirmDeletePhotos(context, deletable.length)) return;
    final notifier = ref.read(capturedPhotosProvider.notifier);
    for (final url in deletable) {
      notifier.remove(url);
    }
    ref.read(gallerySelectionProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(gallerySelectionProvider);
    final deletable = selection.toList();
    return DecoratedBox(
      decoration: const BoxDecoration(color: GalleryColors.background),
      child: SizedBox(
        height: 72,
        child: Row(
          children: [
            // Sharing is not available in this preview, it only shows a message.
            _Action(label: 'Share', icon: Icons.share, onTap: selection.isEmpty ? null : () => shareGalleryPhoto(ref)),
            _Action(
              label: 'Delete',
              icon: Icons.delete_outline_rounded,
              onTap: deletable.isEmpty ? null : () => _delete(context, ref, deletable),
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? GalleryColors.secondary.withValues(alpha: 0.45) : GalleryColors.ink;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          button: true,
          label: label,
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 26, color: color),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom bar shown when albums are picked: Delete removes every photo in them.
/// Favorites is a view of liked photos, so it is skipped.
class AlbumSelectionActionBar extends ConsumerWidget {
  const AlbumSelectionActionBar({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, List<GalleryAlbum> albums) async {
    if (!await confirmDeleteAlbums(context, albums.length)) return;
    final notifier = ref.read(capturedPhotosProvider.notifier);
    for (final album in albums) {
      for (final url in [...ref.read(albumPhotosProvider(album))]) {
        notifier.remove(url);
      }
    }
    ref.read(gallerySelectionProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picked = ref.watch(gallerySelectionProvider);
    final albums = [
      for (final album in GalleryAlbum.values)
        if (album != GalleryAlbum.favorites && picked.contains(album.name)) album,
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(color: GalleryColors.background),
      child: SizedBox(
        height: 72,
        child: Row(
          children: [
            _Action(
              label: 'Delete',
              icon: Icons.delete_outline_rounded,
              onTap: albums.isEmpty ? null : () => _delete(context, ref, albums),
            ),
          ],
        ),
      ),
    );
  }
}
