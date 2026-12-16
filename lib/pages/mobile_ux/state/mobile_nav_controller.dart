import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/mobile_home_screen.dart';
import 'package:portfolio/pages/mobile_ux/mobile_recent_apps_screen.dart';
import 'package:portfolio/pages/mobile_ux/state/phone_app.dart';
import 'package:portfolio/pages/mobile_ux/state/recent_apps_provider.dart';
import 'package:portfolio/pages/mobile_ux/utils/status_bar_style.dart';

/// One entry in the simulated phone's back stack.
class NavigationObject {
  final Widget widget;

  /// Keep the screen mounted (state preserved) while other screens are on top.
  final bool keepAlive;

  /// The app this screen belongs to (`null` for the home screen and Recent apps).
  final PhoneApp? app;

  /// Used to take a picture of the screen for Recent apps.
  final GlobalKey repaintKey = GlobalKey();

  /// Called on system back. Return `false` to consume the event (e.g. switch tab).
  bool Function() onBackReturnsShouldPop;

  NavigationObject({required this.widget, this.keepAlive = false, this.app, bool Function()? onBack})
    : onBackReturnsShouldPop = onBack ?? (() => true);
}

/// Back stack of the simulated Android device shown in "View As Mobile App".
///
/// Auto-disposed, so the phone restarts at the home screen every time the
/// mobile view is opened.
final mobileNavProvider = NotifierProvider.autoDispose<MobileNavController, List<NavigationObject>>(
  MobileNavController.new,
);

class MobileNavController extends Notifier<List<NavigationObject>> {
  /// The app that was open when Recent apps was shown, so that closing Recent apps returns to it.
  PhoneApp? _beforeRecents;

  /// True while a picture of the screen is being taken, so quick taps do not stack up.
  bool _busy = false;

  @override
  List<NavigationObject> build() {
    // Keeps the list of background apps alive as long as the phone is.
    ref.listen(recentAppsProvider, (_, _) {});
    return [_home()];
  }

  static NavigationObject _home() => NavigationObject(widget: const MobileHomeScreen(), keepAlive: true);

  RecentAppsController get _recents => ref.read(recentAppsProvider.notifier);

  NavigationObject get currentScreen => state.last;

  /// Opens an app from the home screen or Recent apps. An app that is already in the background
  /// comes back with its screens as they were.
  void launchApp(PhoneApp app, Widget launch) {
    final recent = _recents.take(app);
    _beforeRecents = null;
    if (recent != null && recent.entries.isNotEmpty) {
      pinStatusIcons(recent.darkStatusIcons);
      state = [state.first, ...recent.entries];
    } else {
      pinStatusIcons(null);
      state = [
        state.first,
        NavigationObject(widget: recent?.launch ?? launch, keepAlive: app.keepsStateInBackground, app: app),
      ];
    }
  }

  /// Back to the home screen (the "home" button). The open app moves to Recent apps.
  Future<void> goHome() async {
    if (_busy || state.length <= 1) return;
    _busy = true;
    try {
      await _moveForegroundAppToBackground();
      if (!ref.mounted) return;
      _beforeRecents = null;
      pinStatusIcons(false);
      state = [state.first];
    } finally {
      _busy = false;
    }
  }

  /// The "recent apps" button: shows Recent apps, or returns to the app it was opened from.
  Future<void> toggleRecents() async {
    if (_busy) return;
    if (state.last.widget is MobileRecentApps) {
      closeRecents();
      return;
    }
    _busy = true;
    try {
      final app = state.last.app;
      await _moveForegroundAppToBackground();
      if (!ref.mounted) return;
      _beforeRecents = app;
      pinStatusIcons(false);
      state = [state.first, NavigationObject(widget: const MobileRecentApps())];
    } finally {
      _busy = false;
    }
  }

  /// Leaves Recent apps for the app that was open before, or the home screen.
  void closeRecents() {
    final app = _beforeRecents;
    _beforeRecents = null;
    final recent = app == null ? null : _recents.of(app);
    if (recent != null) {
      launchApp(app!, recent.launch);
    } else {
      pinStatusIcons(false);
      state = [state.first];
    }
  }

  /// Takes a picture of the app on screen and moves it to the background list.
  Future<void> _moveForegroundAppToBackground() async {
    final top = state.last;
    final app = top.app;
    if (app == null) return;
    final entries = [
      for (final entry in state)
        if (entry.app == app) entry,
    ];
    final dark = darkStatusIcons.value;
    final preview = await _capture(top);
    if (!ref.mounted) {
      preview?.dispose();
      return;
    }
    _recents.bringToFront(
      RecentApp(
        app: app,
        launch: entries.first.widget,
        entries: app.keepsStateInBackground ? entries : const [],
        preview: preview,
        darkStatusIcons: dark,
      ),
    );
  }

  /// A picture of what [entry] is showing, or `null` if it cannot be taken.
  Future<ui.Image?> _capture(NavigationObject entry) async {
    final boundary = entry.repaintKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return null;
    try {
      return await boundary.toImage(pixelRatio: 1).timeout(const Duration(milliseconds: 400));
    } catch (_) {
      return null;
    }
  }

  void push(Widget screen, {bool Function()? onBack, bool keepAlive = false, PhoneApp? app}) {
    state = [
      ...state,
      NavigationObject(widget: screen, keepAlive: keepAlive, app: app ?? state.last.app, onBack: onBack),
    ];
  }

  void pop() {
    if (state.length <= 1) return;
    // Leaving an app's first screen goes home and keeps the app in Recent apps.
    if (state.length == 2 && state.last.app != null) {
      unawaited(goHome());
      return;
    }
    state = state.sublist(0, state.length - 1);
  }

  /// Handles the system back button, honouring the top screen's [NavigationObject.onBackReturnsShouldPop].
  void back() {
    if (state.last.widget is MobileRecentApps) {
      closeRecents();
      return;
    }
    if (currentScreen.onBackReturnsShouldPop()) pop();
  }

  /// Lets an already-pushed screen register its own back handler.
  void setOnBackFor(Widget target, bool Function() onBack) {
    for (final item in state) {
      if (identical(item.widget, target)) {
        item.onBackReturnsShouldPop = onBack;
        break;
      }
    }
    // The screen may be waiting in the background.
    for (final recent in ref.read(recentAppsProvider)) {
      for (final item in recent.entries) {
        if (identical(item.widget, target)) item.onBackReturnsShouldPop = onBack;
      }
    }
  }
}
