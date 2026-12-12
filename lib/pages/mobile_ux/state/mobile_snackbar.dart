import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A message shown by the simulated phone's snackbar.
class MobileSnackbarMessage {
  const MobileSnackbarMessage({required this.id, required this.text, required this.bottomOffset});

  /// Changes on every [MobileSnackbarController.show], so repeated identical
  /// messages still replay the enter animation.
  final int id;
  final String text;

  /// Distance from the bottom of the phone screen (clears floating navigation).
  final double bottomOffset;
}

/// Snackbar shown inside the simulated phone, above whichever app is open.
///
/// Page-level `ScaffoldMessenger`s belong to the browser window, not the
/// device, and the device holds several Scaffolds at once.
final mobileSnackbarProvider = NotifierProvider.autoDispose<MobileSnackbarController, MobileSnackbarMessage?>(
  MobileSnackbarController.new,
);

class MobileSnackbarController extends Notifier<MobileSnackbarMessage?> {
  static const defaultOffset = 16.0;
  static const _duration = Duration(seconds: 3);

  Timer? _timer;
  int _nextId = 0;

  @override
  MobileSnackbarMessage? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(String text, {double bottomOffset = defaultOffset}) {
    _timer?.cancel();
    state = MobileSnackbarMessage(id: _nextId++, text: text, bottomOffset: bottomOffset);
    _timer = Timer(_duration, dismiss);
  }

  void dismiss() {
    _timer?.cancel();
    state = null;
  }
}
