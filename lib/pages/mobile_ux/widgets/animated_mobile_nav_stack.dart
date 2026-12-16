import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';

/// Renders the top of the mobile back stack with enter/exit transitions.
///
/// Screens marked `keepAlive` stay mounted (with tickers paused) underneath.
class AnimatedMobileNavStack extends StatefulWidget {
  final List<NavigationObject> stack;

  /// Screens of apps in the background: kept mounted but hidden, so the app returns as it was.
  final List<NavigationObject> background;

  const AnimatedMobileNavStack({super.key, required this.stack, this.background = const []});

  @override
  State<AnimatedMobileNavStack> createState() => _AnimatedMobileNavStackState();
}

class _AnimatedMobileNavStackState extends State<AnimatedMobileNavStack> with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _exitController;
  late final Animation<double> _enterCurved;
  late final Animation<double> _exitCurved;
  Widget? _exitingWidget;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(vsync: this, duration: const Duration(milliseconds: 280), value: 1.0);
    _exitController = AnimationController(vsync: this, duration: const Duration(milliseconds: 240), value: 0.0);
    _enterCurved = CurvedAnimation(parent: _enterController, curve: Easing.emphasizedDecelerate);
    _exitCurved = CurvedAnimation(parent: _exitController, curve: Easing.emphasizedAccelerate);
    _exitController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && _exitingWidget != null && mounted) {
        setState(() {
          _exitingWidget = null;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant AnimatedMobileNavStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldLen = oldWidget.stack.length;
    final newLen = widget.stack.length;

    if (newLen > oldLen) {
      _exitingWidget = null;
      _exitController.value = 0.0;
      _enterController.forward(from: 0.0);
    } else if (newLen < oldLen && oldWidget.stack.isNotEmpty) {
      _enterController.value = 1.0;
      final leaving = oldWidget.stack.last;
      // An app that moved to the background is not animated out: its screen is still mounted.
      if (!widget.background.any((e) => identical(e, leaving))) {
        _exitingWidget = leaving.widget;
        _exitController.reverse(from: 1.0);
      }
    }
  }

  @override
  void dispose() {
    _enterController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  Widget _buildTransition(Widget child, Animation<double> animation) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(animation),
        child: ScaleTransition(scale: Tween<double>(begin: 0.92, end: 1.0).animate(animation), child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stack = widget.stack;
    final topIndex = stack.length - 1;

    return Stack(
      fit: StackFit.expand,
      children: [
        for (final entry in widget.background) _layer(entry, top: false, offstage: true),
        for (int i = 0; i < stack.length; i++)
          if (i == topIndex || stack[i].keepAlive)
            _layer(stack[i], top: i == topIndex, animation: (i == topIndex && i > 0) ? _enterCurved : null),
        if (_exitingWidget != null) IgnorePointer(child: _buildTransition(_exitingWidget!, _exitCurved)),
      ],
    );
  }

  /// One screen. The key stays the same when a screen moves between the stack and the background,
  /// so its state survives.
  Widget _layer(NavigationObject entry, {required bool top, bool offstage = false, Animation<double>? animation}) {
    return Offstage(
      key: ObjectKey(entry),
      offstage: offstage,
      child: TickerMode(
        enabled: top && !offstage,
        child: IgnorePointer(
          ignoring: !top,
          child: _buildTransition(
            RepaintBoundary(key: entry.repaintKey, child: entry.widget),
            animation ?? const AlwaysStoppedAnimation(1.0),
          ),
        ),
      ),
    );
  }
}
