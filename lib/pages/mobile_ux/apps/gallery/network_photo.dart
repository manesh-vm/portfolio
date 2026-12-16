import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';

/// Small photo for grids, album covers and the thumbnail strip.
///
/// Bundled photos load their 320 px thumbnail (never the full image), and captured photos are
/// decoded at a reduced size, so scrolling a long grid stays light.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({super.key, required this.url, this.semanticLabel});

  final String url;
  final String? semanticLabel;

  static const int _decodeWidth = 360;

  @override
  Widget build(BuildContext context) {
    if (isAssetPhoto(url)) {
      return Image.asset(
        thumbAssetPath(url),
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => wasSynchronouslyLoaded
            ? child
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 180),
                child: child,
              ),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      cacheWidth: _decodeWidth,
      semanticLabel: semanticLabel,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const Center(child: CircularProgressIndicator()),
      errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
    );
  }
}
