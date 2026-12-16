import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';

/// The phone's wallpaper, the first photo of the "Wallpaper" album.
/// The `asset:` prefix marks a bundled image instead of a captured one.
const String wallpaperPhoto = 'asset:$wallpaperAssetPath';

bool isAssetPhoto(String url) => url.startsWith('asset:');

/// Photos taken with the simulated Camera app (blob/file URLs), oldest first.
///
/// Shared by the Camera and Gallery apps; lives for the browser session.
final capturedPhotosProvider = NotifierProvider<CapturedPhotosNotifier, List<String>>(CapturedPhotosNotifier.new);

/// The bundled sample photos the Gallery starts with. Overridden in tests.
final samplePhotosProvider = Provider<List<GallerySample>>((ref) => gallerySamples);

/// Sample photos deleted during this session.
final removedSamplesProvider = NotifierProvider<RemovedSamplesNotifier, Set<String>>(RemovedSamplesNotifier.new);

class RemovedSamplesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void add(String url) => state = {...state, url};
}

class CapturedPhotosNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void add(String url) {
    ref.read(photoMetaProvider.notifier).record(url);
    state = [...state, url];
  }

  /// Deletes a photo: a captured one is dropped, a bundled sample is hidden for the session.
  void remove(String url) {
    if (isAssetPhoto(url)) {
      ref.read(removedSamplesProvider.notifier).add(url);
      return;
    }
    final index = state.indexOf(url);
    if (index >= 0) removeAt(index);
  }

  void removeAt(int index) {
    if (index < 0 || index >= state.length) return;
    ref.read(photoMetaProvider.notifier).forget(state[index]);
    state = [...state]..removeAt(index);
  }
}

/// Everything the Gallery lists, oldest first: the remaining sample photos by date, then captured photos.
final galleryPhotosProvider = Provider<List<String>>((ref) {
  final removed = ref.watch(removedSamplesProvider);
  final meta = ref.watch(photoMetaProvider);
  final samples = [
    for (final sample in ref.watch(samplePhotosProvider))
      if (!removed.contains(sample.url)) sample.url,
  ]..sort((a, b) => (meta[a]?.takenAt ?? DateTime(0)).compareTo(meta[b]?.takenAt ?? DateTime(0)));
  return [...samples, ...ref.watch(capturedPhotosProvider)];
});

/// Photos of one album, oldest first. Photos from the Camera app belong to Camera.
final albumPhotosProvider = Provider.family<List<String>, GalleryAlbum>((ref, album) {
  final all = ref.watch(galleryPhotosProvider);
  if (album == GalleryAlbum.favorites) {
    final meta = ref.watch(photoMetaProvider);
    return [
      for (final url in all)
        if (meta[url]?.favorite ?? false) url,
    ];
  }
  final albums = {for (final sample in ref.watch(samplePhotosProvider)) sample.url: sample.album};
  return [
    for (final url in all)
      if ((albums[url] ?? GalleryAlbum.camera) == album) url,
  ];
});

/// Which album a photo is stored in (for its details).
final photoAlbumProvider = Provider.family<GalleryAlbum, String>((ref, url) {
  for (final sample in ref.watch(samplePhotosProvider)) {
    if (sample.url == url) return sample.album;
  }
  return GalleryAlbum.camera;
});

/// When a photo was taken and whether it is a favourite.
class PhotoMeta {
  const PhotoMeta({required this.takenAt, this.favorite = false});

  final DateTime takenAt;
  final bool favorite;

  PhotoMeta copyWith({bool? favorite}) => PhotoMeta(takenAt: takenAt, favorite: favorite ?? this.favorite);
}

/// Per-photo details, keyed by photo URL.
final photoMetaProvider = NotifierProvider<PhotoMetaNotifier, Map<String, PhotoMeta>>(PhotoMetaNotifier.new);

class PhotoMetaNotifier extends Notifier<Map<String, PhotoMeta>> {
  @override
  Map<String, PhotoMeta> build() {
    final now = DateTime.now();
    return {
      for (final sample in ref.read(samplePhotosProvider))
        sample.url: PhotoMeta(takenAt: sample.takenAt(now), favorite: sample.favorite),
    };
  }

  void record(String url, {DateTime? takenAt}) {
    state = {...state, url: PhotoMeta(takenAt: takenAt ?? DateTime.now())};
  }

  void forget(String url) {
    if (!state.containsKey(url)) return;
    state = {...state}..remove(url);
  }

  void toggleFavorite(String url) {
    final meta = state[url];
    if (meta == null) return;
    state = {...state, url: meta.copyWith(favorite: !meta.favorite)};
  }
}

/// Photos taken on one calendar day. [indexes] point into the full photo list,
/// newest first, because the viewer pages by index into that list.
class PhotoDaySection {
  const PhotoDaySection({required this.label, required this.indexes});

  final String label;
  final List<int> indexes;
}

/// Groups [photos] (oldest first) by the day they were taken, newest day first.
///
/// Labels are "Today", "Yesterday", "15 Dec" and, for other years, "15 Dec 2025".
/// Photos without recorded details count as taken [now].
List<PhotoDaySection> groupPhotosByDay(
  List<String> photos,
  Map<String, PhotoMeta> meta, {
  DateTime? now,
  bool Function(String url)? include,
}) {
  final today = now ?? DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final byDay = <DateTime, List<int>>{};
  for (var i = photos.length - 1; i >= 0; i--) {
    if (include != null && !include(photos[i])) continue;
    final taken = meta[photos[i]]?.takenAt ?? today;
    final day = DateTime(taken.year, taken.month, taken.day);
    byDay.putIfAbsent(day, () => []).add(i);
  }
  final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
  return [for (final day in days) PhotoDaySection(label: _dayLabel(day, todayDate), indexes: byDay[day]!)];
}

String _dayLabel(DateTime day, DateTime today) {
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  return day.year == today.year ? DateFormat('d MMM').format(day) : DateFormat('d MMM y').format(day);
}

/// "Dec 16, 2026" style date and "11:22 AM" style time for the viewer.
String formatPhotoDate(DateTime time) => DateFormat('MMM d, y').format(time);

String formatPhotoTime(DateTime time) => DateFormat('h:mm a').format(time);
