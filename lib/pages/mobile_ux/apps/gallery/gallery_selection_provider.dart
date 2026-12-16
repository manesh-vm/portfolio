import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the Gallery is in selection mode (checks on tiles, "Select items" header).
///
/// It stays on when nothing is picked yet, like One UI, and ends with [GallerySelectionNotifier.clear].
final gallerySelectModeProvider = NotifierProvider<GallerySelectModeNotifier, bool>(GallerySelectModeNotifier.new);

class GallerySelectModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) {
    if (state != value) state = value;
  }
}

/// Photos picked in selection mode (by URL).
final gallerySelectionProvider = NotifierProvider<GallerySelectionNotifier, Set<String>>(GallerySelectionNotifier.new);

class GallerySelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String url) {
    state = state.contains(url) ? ({...state}..remove(url)) : {...state, url};
  }

  /// Starts selection mode with [url] picked (long press).
  void select(String url) {
    ref.read(gallerySelectModeProvider.notifier).set(true);
    if (!state.contains(url)) state = {...state, url};
  }

  /// Picks or unpicks [urls] together (a day header's check).
  void setMany(Iterable<String> urls, {required bool selected}) {
    state = selected ? {...state, ...urls} : ({...state}..removeAll(urls));
  }

  void selectAll(Iterable<String> urls) => state = {...urls};

  /// Leaves selection mode and forgets the picks.
  void clear() {
    ref.read(gallerySelectModeProvider.notifier).set(false);
    if (state.isNotEmpty) state = const {};
  }
}
