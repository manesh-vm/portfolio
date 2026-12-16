import 'package:intl/intl.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';

/// A made-up file name and folder, so Details looks like a photo saved on an Android phone.
/// They are not the real file names of the bundled images.
class MockFileInfo {
  const MockFileInfo({required this.name, required this.folder, this.seed = 0});

  final String name;
  final String folder;

  /// Varies the made-up camera details from photo to photo.
  final int seed;

  String get device => 'Samsung SM-S918B';

  String get sizeLine {
    final mb = 1.2 + (seed % 23) / 10;
    return '${mb.toStringAsFixed(2)} MB | 3000x4000 | 12MP';
  }

  String get cameraLine {
    const iso = [50, 64, 100, 125, 200, 320, 400];
    const shutter = [30, 50, 60, 100, 120, 250, 500, 1000];
    return 'ISO ${iso[seed % iso.length]} | 23mm | 0.0ev | F1.8 | 1/${shutter[(seed ~/ 7) % shutter.length]} s';
  }

  String get path => '$folder/$name';

  /// Camera photos are named like Samsung's `20261216_082000.jpg`, the others as downloads or
  /// wallpapers that were saved from elsewhere.
  factory MockFileInfo.of({required GalleryAlbum album, required DateTime takenAt, int seed = 0}) {
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(takenAt);
    const root = '/Internal storage';
    switch (album) {
      case GalleryAlbum.wallpaper:
        return MockFileInfo(name: 'wallpaper_$stamp.jpg', folder: '$root/Pictures/Wallpapers', seed: seed);
      case GalleryAlbum.uae:
      case GalleryAlbum.kerala:
        return MockFileInfo(name: 'IMG_$stamp.jpg', folder: '$root/Pictures/${album.title}', seed: seed);
      case GalleryAlbum.camera:
      case GalleryAlbum.favorites:
        return MockFileInfo(name: '$stamp.jpg', folder: '$root/DCIM/Camera', seed: seed);
    }
  }
}
