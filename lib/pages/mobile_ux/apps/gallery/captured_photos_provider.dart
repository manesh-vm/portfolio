import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Photos taken with the simulated Camera app (blob/file URLs), oldest first.
///
/// Shared by the Camera and Gallery apps; lives for the browser session.
final capturedPhotosProvider = NotifierProvider<CapturedPhotosNotifier, List<String>>(CapturedPhotosNotifier.new);

class CapturedPhotosNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void add(String url) => state = [...state, url];

  void removeAt(int index) {
    if (index < 0 || index >= state.length) return;
    state = [...state]..removeAt(index);
  }
}
