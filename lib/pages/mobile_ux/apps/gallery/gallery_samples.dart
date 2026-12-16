/// Albums of the Gallery app. Photos taken with the Camera app belong to [camera].
enum GalleryAlbum {
  camera('Camera'),
  uae('UAE'),
  kerala('Kerala'),
  wallpaper('Wallpaper'),
  favorites('Favorites');

  const GalleryAlbum(this.title);

  final String title;
}

/// One bundled sample photo. Its URL uses the `asset:` prefix.
///
/// The photo was taken [daysAgo] days ago at [hour]:[minute], so day headings such as "Today" and
/// "Yesterday" stay true whenever the page is opened.
class GallerySample {
  const GallerySample(
    this.path,
    this.album, {
    required this.daysAgo,
    this.hour = 12,
    this.minute = 0,
    this.favorite = false,
  });

  final String path;
  final GalleryAlbum album;
  final int daysAgo;
  final int hour;
  final int minute;
  final bool favorite;

  String get url => 'asset:$path';

  /// When the photo was taken, never later than [now].
  DateTime takenAt(DateTime now) {
    final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysAgo));
    final at = DateTime(day.year, day.month, day.day, hour, minute);
    if (!at.isAfter(now)) return at;
    // Later today than it is now: take it a little before now, but still today.
    final earlier = now.subtract(Duration(minutes: 5 + minute));
    return earlier.isBefore(day) ? day : earlier;
  }
}

/// Asset path of the phone's own wallpaper, which is also the first photo of the Wallpaper album.
const String wallpaperAssetPath = 'assets/images/wallpaper.webp';

/// Small version of a bundled photo for grids, covers and the thumbnail strip.
///
/// `asset:assets/gallery/app/gallery/camera/x.webp` becomes `assets/gallery/app/gallery/camera/thumbs/x.webp`.
String thumbAssetPath(String url) {
  final path = url.substring('asset:'.length);
  if (path == wallpaperAssetPath) return 'assets/gallery/app/gallery/wallpaper/thumbs/current.webp';
  final slash = path.lastIndexOf('/');
  return '${path.substring(0, slash)}/thumbs/${path.substring(slash + 1)}';
}

const _camera = GalleryAlbum.camera;
const _uae = GalleryAlbum.uae;
const _kerala = GalleryAlbum.kerala;
const _wallpaper = GalleryAlbum.wallpaper;

/// The wallpaper that is on the home screen.
const GallerySample currentWallpaperSample = GallerySample(
  wallpaperAssetPath,
  _wallpaper,
  daysAgo: 58,
  hour: 9,
  minute: 30,
);

/// The sample library: the author's own photos, so the Gallery looks lived in.
const List<GallerySample> gallerySamples = [
  // Camera
  GallerySample(
    'assets/gallery/app/gallery/camera/sunset_skyline.webp',
    _camera,
    daysAgo: 0,
    hour: 7,
    minute: 48,
    favorite: true,
  ),
  GallerySample('assets/gallery/app/gallery/camera/glass_tower.webp', _camera, daysAgo: 0, hour: 8, minute: 20),
  GallerySample('assets/gallery/app/gallery/camera/marina_tower.webp', _camera, daysAgo: 1, hour: 17, minute: 31),
  GallerySample('assets/gallery/app/gallery/camera/city_sunset_street.webp', _camera, daysAgo: 1, hour: 18, minute: 12),
  GallerySample('assets/gallery/app/gallery/camera/skyline_lawn.webp', _camera, daysAgo: 2, hour: 17, minute: 5),
  GallerySample('assets/gallery/app/gallery/camera/park_pavement.webp', _camera, daysAgo: 2, hour: 17, minute: 40),
  GallerySample('assets/gallery/app/gallery/camera/bridge_highway.webp', _camera, daysAgo: 4, hour: 12, minute: 46),
  GallerySample('assets/gallery/app/gallery/camera/paddy_field.webp', _camera, daysAgo: 6, hour: 16, minute: 50),
  GallerySample('assets/gallery/app/gallery/camera/valley_green.webp', _camera, daysAgo: 6, hour: 17, minute: 19),
  GallerySample('assets/gallery/app/gallery/camera/valley_mountains.webp', _camera, daysAgo: 6, hour: 17, minute: 32),
  // UAE
  GallerySample(
    'assets/gallery/app/gallery/uae/arched_corridor.webp',
    _uae,
    daysAgo: 12,
    hour: 18,
    minute: 4,
    favorite: true,
  ),
  GallerySample('assets/gallery/app/gallery/uae/white_plaza.webp', _uae, daysAgo: 12, hour: 18, minute: 9),
  GallerySample('assets/gallery/app/gallery/uae/stacked_hotel.webp', _uae, daysAgo: 13, hour: 15, minute: 7),
  GallerySample(
    'assets/gallery/app/gallery/uae/burj_tip.webp',
    _uae,
    daysAgo: 14,
    hour: 17,
    minute: 12,
    favorite: true,
  ),
  GallerySample('assets/gallery/app/gallery/uae/museum_cubes.webp', _uae, daysAgo: 20, hour: 16, minute: 48),
  GallerySample(
    'assets/gallery/app/gallery/uae/museum_dome.webp',
    _uae,
    daysAgo: 20,
    hour: 16,
    minute: 50,
    favorite: true,
  ),
  // Kerala
  GallerySample(
    'assets/gallery/app/gallery/kerala/tea_hills.webp',
    _kerala,
    daysAgo: 30,
    hour: 11,
    minute: 20,
    favorite: true,
  ),
  GallerySample('assets/gallery/app/gallery/kerala/hill_road.webp', _kerala, daysAgo: 30, hour: 17, minute: 29),
  GallerySample(
    'assets/gallery/app/gallery/kerala/lake_raft.webp',
    _kerala,
    daysAgo: 33,
    hour: 13,
    minute: 29,
    favorite: true,
  ),
  GallerySample('assets/gallery/app/gallery/kerala/temple.webp', _kerala, daysAgo: 36, hour: 11, minute: 21),
  // Wallpaper
  currentWallpaperSample,
  GallerySample('assets/gallery/app/gallery/wallpaper/burj_night.webp', _wallpaper, daysAgo: 40, hour: 21, minute: 2),
  GallerySample('assets/gallery/app/gallery/wallpaper/wing_clouds.webp', _wallpaper, daysAgo: 50, hour: 17, minute: 32),
  GallerySample('assets/gallery/app/gallery/wallpaper/dusk_lamp.webp', _wallpaper, daysAgo: 52, hour: 18, minute: 50),
];
