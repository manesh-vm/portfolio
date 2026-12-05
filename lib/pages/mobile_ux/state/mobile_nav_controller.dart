import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/mobile_home_screen.dart';

/// One entry in the simulated phone's back stack.
class NavigationObject {
  final Widget widget;

  /// Keep the screen mounted (state preserved) while other screens are on top.
  final bool keepAlive;

  /// Called on system back. Return `false` to consume the event (e.g. switch tab).
  bool Function() onBackReturnsShouldPop;

  NavigationObject({required this.widget, this.keepAlive = false, bool Function()? onBack})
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
  @override
  List<NavigationObject> build() => [_home()];

  static NavigationObject _home() => NavigationObject(widget: const MobileHomeScreen(), keepAlive: true);

  NavigationObject get currentScreen => state.last;

  /// Back to the home screen, clearing the stack (the "home" button).
  void reset() => state = [_home()];

  void push(Widget screen, {bool Function()? onBack, bool keepAlive = false}) {
    state = [...state, NavigationObject(widget: screen, keepAlive: keepAlive, onBack: onBack)];
  }

  void pop() {
    if (state.length > 1) state = state.sublist(0, state.length - 1);
  }

  /// Handles the system back button, honouring the top screen's [NavigationObject.onBackReturnsShouldPop].
  void back() {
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
  }
}
