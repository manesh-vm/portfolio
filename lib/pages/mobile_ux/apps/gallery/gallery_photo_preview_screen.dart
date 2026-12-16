import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/mock_file_info.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/delete_confirmation.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/photo_thumbnail_strip.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';
import 'package:portfolio/pages/mobile_ux/utils/status_bar_style.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/share_photo.dart';

/// Swipeable, zoomable photo viewer with favorite, share, delete and details.
///
/// Like Samsung Gallery, the page is white while the bars are showing and
/// turns black when a tap hides them.
class GalleryPhotoPreviewScreen extends ConsumerStatefulWidget {
  const GalleryPhotoPreviewScreen({super.key, required this.initialIndex, this.sequence});

  /// Index into the photos being viewed.
  final int initialIndex;

  /// The photos to page through (an album or everything), newest first, so the strip starts with the most recent. Defaults to the captured photos.
  final List<String>? sequence;

  @override
  ConsumerState<GalleryPhotoPreviewScreen> createState() => _GalleryPhotoPreviewScreenState();
}

class _GalleryPhotoPreviewScreenState extends ConsumerState<GalleryPhotoPreviewScreen> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex);
  late int _currentIndex = widget.initialIndex;
  bool _showChrome = true;
  bool _details = false;

  @override
  void initState() {
    super.initState();
    claimStatusIcons(this, dark: true);
    // Back closes the details first, then the viewer.
    ref.read(mobileNavProvider.notifier).setOnBackFor(widget, () {
      if (_details) {
        setState(() => _details = false);
        return false;
      }
      return true;
    });
  }

  @override
  void dispose() {
    releaseStatusIcons(this);
    _controller.dispose();
    super.dispose();
  }

  void _toggleChrome() {
    setState(() => _showChrome = !_showChrome);
    claimStatusIcons(this, dark: _showChrome);
  }

  void _goTo(int index) =>
      _controller.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);

  void _share(String url) => shareGalleryPhoto(ref);

  Future<void> _confirmDelete(List<String> photos) async {
    if (!await confirmDeletePhotos(context, 1) || !mounted) return;
    final remaining = photos.length - 1;
    final index = _currentIndex.clamp(0, photos.length - 1);
    ref.read(capturedPhotosProvider.notifier).remove(photos[index]);
    if (remaining == 0) {
      ref.read(mobileNavProvider.notifier).pop();
    } else if (_currentIndex >= remaining) {
      setState(() => _currentIndex = remaining - 1);
    }
  }

  void _openDetails() => setState(() => _details = true);

  void _closeDetails() => setState(() => _details = false);

  ImageProvider _provider(String url) =>
      isAssetPhoto(url) ? AssetImage(url.substring('asset:'.length)) : NetworkImage(url);

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(galleryPhotosProvider);
    final captured = ref.watch(capturedPhotosProvider);
    final meta = ref.watch(photoMetaProvider);
    final sequence = widget.sequence;
    final photos = sequence == null
        ? captured
        : [
            for (final url in sequence)
              if (all.contains(url)) url,
          ];
    if (photos.isEmpty) return const Scaffold();

    final index = _currentIndex.clamp(0, photos.length - 1);
    final url = photos[index];
    final current = meta[url];
    final favorite = current?.favorite ?? false;
    const duration = Duration(milliseconds: 250);

    final chrome = _showChrome && !_details;
    final taken = current?.takenAt ?? DateTime.now();
    final file = MockFileInfo.of(
      album: ref.watch(photoAlbumProvider(url)),
      takenAt: taken,
      seed: url.hashCode & 0xffff,
    );

    return AnimatedContainer(
      duration: duration,
      color: _showChrome ? const Color(0xFFF6F6F6) : Colors.black,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final panelHeight = constraints.maxHeight * 0.5;
            const slide = Duration(milliseconds: 320);
            return Stack(
              children: [
                // The photo slides up to make room for the details.
                AnimatedPositioned(
                  duration: slide,
                  curve: Curves.easeOutCubic,
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: _details ? panelHeight : 0,
                  child: Column(
                    children: [
                      AnimatedSize(
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: chrome
                            ? _ViewerTopBar(onBack: ref.read(mobileNavProvider.notifier).pop, onDetails: _openDetails)
                            : SizedBox(width: double.infinity, height: _details ? MobileMetrics.statusBarHeight : 0),
                      ),
                      Expanded(
                        child: PhotoViewGallery.builder(
                          backgroundDecoration: const BoxDecoration(color: Colors.transparent),
                          scrollPhysics: const BouncingScrollPhysics(),
                          itemCount: photos.length,
                          pageController: _controller,
                          onPageChanged: (index) => setState(() => _currentIndex = index),
                          builder: (context, index) => PhotoViewGalleryPageOptions(
                            imageProvider: _provider(photos[index]),
                            initialScale: PhotoViewComputedScale.contained,
                            minScale: PhotoViewComputedScale.contained * 0.8,
                            maxScale: PhotoViewComputedScale.covered * 2.0,
                            onTapUp: (context, details, value) => _toggleChrome(),
                            heroAttributes: PhotoViewHeroAttributes(tag: 'image$index'),
                          ),
                          loadingBuilder: (context, event) => const Center(
                            child: SizedBox(width: 20.0, height: 20.0, child: CircularProgressIndicator()),
                          ),
                        ),
                      ),
                      AnimatedSize(
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.bottomCenter,
                        child: chrome
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (photos.length > 1)
                                    PhotoThumbnailStrip(
                                      photos: photos,
                                      currentIndex: index,
                                      onSelect: _goTo,
                                      onScrollSelect: _controller.jumpToPage,
                                    ),
                                  SizedBox(
                                    height: 64,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        _ActionButton(
                                          tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
                                          icon: favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                          color: favorite ? GalleryColors.favorite : GalleryColors.ink,
                                          onPressed: () => ref.read(photoMetaProvider.notifier).toggleFavorite(url),
                                        ),
                                        _ActionButton(
                                          tooltip: 'Share',
                                          icon: Icons.share,
                                          onPressed: () => _share(url),
                                        ),
                                        _ActionButton(
                                          tooltip: 'Delete',
                                          icon: Icons.delete_outline_rounded,
                                          onPressed: () => _confirmDelete(photos),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
                // With the details open the photo fills the whole top area.
                AnimatedPositioned(
                  duration: slide,
                  curve: Curves.easeOutCubic,
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: _details ? panelHeight : 0,
                  child: IgnorePointer(
                    ignoring: !_details,
                    child: AnimatedOpacity(
                      duration: slide,
                      opacity: _details ? 1 : 0,
                      child: Image(image: _provider(url), fit: BoxFit.cover, alignment: Alignment.center),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: slide,
                  curve: Curves.easeOutCubic,
                  left: 0,
                  right: 0,
                  bottom: _details ? 0 : -panelHeight,
                  height: panelHeight,
                  child: _DetailsPanel(taken: taken, file: file),
                ),
                if (_details)
                  Positioned(
                    left: 10,
                    top: MobileMetrics.statusBarHeight + 6,
                    child: _BackButton(onPressed: _closeDetails),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.tooltip, required this.icon, required this.onPressed, this.color});

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 26,
        color: onPressed == null ? GalleryColors.secondary.withValues(alpha: 0.4) : (color ?? GalleryColors.ink),
      ),
    );
  }
}

/// Back arrow and a three-dot menu (Details), on a light translucent bar below the status bar.
class _ViewerTopBar extends StatelessWidget {
  const _ViewerTopBar({required this.onBack, required this.onDetails});

  final VoidCallback onBack;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF6F6F6),
      child: Padding(
        padding: const EdgeInsets.only(top: MobileMetrics.statusBarHeight),
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: Row(
            children: [
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Back',
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: GalleryColors.ink),
              ),
              const Spacer(),
              PopupMenuButton<int>(
                tooltip: 'More options',
                icon: const Icon(Icons.more_vert_rounded, color: GalleryColors.ink),
                color: const Color(0xFFF5F5F5),
                surfaceTintColor: Colors.transparent,
                clipBehavior: Clip.antiAlias,
                menuPadding: EdgeInsets.zero,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                onSelected: (_) => onDetails(),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 0,
                    padding: EdgeInsets.zero,
                    height: 46,
                    child: ColoredBox(
                      color: Color(0xFFE6E6E6),
                      child: SizedBox(
                        width: 112,
                        height: 46,
                        child: Padding(
                          padding: EdgeInsets.only(left: 18),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text('Details', style: TextStyle(fontSize: 15, color: GalleryColors.ink)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back arrow on the photo while the details are open.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.75),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: 'Back',
        onPressed: onPressed,
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: GalleryColors.ink),
      ),
    );
  }
}

/// One UI style details: date and time, file name and folder, then the camera facts.
class _DetailsPanel extends StatelessWidget {
  const _DetailsPanel({required this.taken, required this.file});

  final DateTime taken;
  final MockFileInfo file;

  @override
  Widget build(BuildContext context) {
    final when =
        '${DateFormat('EEEE, d MMMM y').format(taken)} \u00b7 ${DateFormat('h:mm a').format(taken).toLowerCase()}';
    const grey = TextStyle(fontSize: 14, color: GalleryColors.secondary, height: 1.5);
    return ColoredBox(
      color: const Color(0xFFFCFCFD),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
        child: DefaultTextStyle(
          style: const TextStyle(decoration: TextDecoration.none, color: GalleryColors.ink),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                when,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: GalleryColors.ink),
              ),
              const SizedBox(height: 4),
              Text(file.name, style: grey),
              Text(file.folder, style: grey),
              const SizedBox(height: 26),
              Text(file.device, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(file.sizeLine, style: grey),
              Text(file.cameraLine, style: grey),
            ],
          ),
        ),
      ),
    );
  }
}
