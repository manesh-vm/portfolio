import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/state/phone_app.dart';

/// An app that was opened and is now in the background.
class RecentApp {
  const RecentApp({
    required this.app,
    required this.launch,
    required this.entries,
    required this.preview,
    required this.darkStatusIcons,
  });

  final PhoneApp app;

  /// The app's first screen, used to start it again when [entries] is empty.
  final Widget launch;

  /// The app's screens, kept mounted so it comes back exactly as it was. Empty for apps that do not
  /// keep their state.
  final List<NavigationObject> entries;

  /// A picture of what the app was showing when it was left.
  final ui.Image? preview;

  final bool darkStatusIcons;
}

/// Apps in the background, most recent first. Lives as long as the phone is shown.
final recentAppsProvider = NotifierProvider.autoDispose<RecentAppsController, List<RecentApp>>(
  RecentAppsController.new,
);

class RecentAppsController extends Notifier<List<RecentApp>> {
  // Mirror of the state: it cannot be read while the provider is being disposed.
  List<RecentApp> _current = const [];

  @override
  List<RecentApp> build() {
    ref.onDispose(() {
      for (final recent in _current) {
        recent.preview?.dispose();
      }
    });
    return _current = const [];
  }

  void _set(List<RecentApp> value) => state = _current = value;

  void bringToFront(RecentApp recent) {
    for (final old in state.where((r) => r.app == recent.app)) {
      _disposePreview(old);
    }
    _set([recent, ...state.where((r) => r.app != recent.app)]);
  }

  /// Removes an app from the list because it is being opened again.
  RecentApp? take(PhoneApp app) {
    for (final recent in state) {
      if (recent.app == app) {
        _set([...state]..remove(recent));
        _disposePreview(recent);
        return recent;
      }
    }
    return null;
  }

  RecentApp? of(PhoneApp app) {
    for (final recent in state) {
      if (recent.app == app) return recent;
    }
    return null;
  }

  void dismiss(PhoneApp app) => take(app);

  void dismissAll() {
    final old = state;
    _set(const []);
    old.forEach(_disposePreview);
  }

  // The picture may still be painting this frame, so free it afterwards.
  void _disposePreview(RecentApp recent) {
    final image = recent.preview;
    if (image == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => image.dispose());
  }
}
