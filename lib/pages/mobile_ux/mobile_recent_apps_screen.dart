import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/state/recent_apps_provider.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';

/// Recent apps: a card per app with a picture of the screen it was left on.
/// Tap a card to open the app, swipe it up to close it.
class MobileRecentApps extends ConsumerStatefulWidget {
  const MobileRecentApps({super.key});

  @override
  ConsumerState<MobileRecentApps> createState() => _MobileRecentAppsState();
}

class _MobileRecentAppsState extends ConsumerState<MobileRecentApps> {
  bool _closingAll = false;

  /// Lets the cards fly up first, then empties the list.
  Future<void> _closeAll() async {
    if (_closingAll) return;
    setState(() => _closingAll = true);
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    ref.read(recentAppsProvider.notifier).dismissAll();
  }

  @override
  Widget build(BuildContext context) {
    final recents = ref.watch(recentAppsProvider);
    final nav = ref.read(mobileNavProvider.notifier);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage('assets/images/wallpaper.webp'), fit: BoxFit.cover),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14.0, sigmaY: 14.0),
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.18),
            // A tap on the empty space goes home, like Android.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: nav.goHome,
              child: recents.isEmpty
                  ? const _EmptyState()
                  : Column(
                      children: [
                        const SizedBox(height: MobileMetrics.statusBarHeight + 16),
                        Expanded(
                          child: _Cards(recents: recents, closing: _closingAll),
                        ),
                        AnimatedOpacity(
                          opacity: _closingAll ? 0 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: _CloseAllButton(onPressed: _closeAll),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: Colors.white24),
        ),
        child: const Text(
          'No recently used apps',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

const _cardGap = 16.0;

/// Settles the list on a card, so it never rests between two of them.
class _CardSnapPhysics extends ScrollPhysics {
  const _CardSnapPhysics(this.stops, {super.parent});

  final List<double> stops;

  @override
  _CardSnapPhysics applyTo(ScrollPhysics? ancestor) => _CardSnapPhysics(stops, parent: buildParent(ancestor));

  double _target(ScrollMetrics position, double velocity) {
    var nearest = 0;
    for (var i = 1; i < stops.length; i++) {
      if ((stops[i] - position.pixels).abs() < (stops[nearest] - position.pixels).abs()) nearest = i;
    }
    // A decent fling moves on to the next card in that direction.
    if (velocity.abs() > 250) {
      final forward = velocity > 0;
      final beyond = stops.where((s) => forward ? s > position.pixels + 1 : s < position.pixels - 1);
      if (beyond.isNotEmpty) {
        nearest = stops.indexOf(
          forward ? beyond.reduce((a, b) => a < b ? a : b) : beyond.reduce((a, b) => a > b ? a : b),
        );
      }
    }
    return stops[nearest].clamp(position.minScrollExtent, position.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if (stops.isEmpty) return super.createBallisticSimulation(position, velocity);
    // Over the edge: let the default physics bring it back.
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final target = _target(position, velocity);
    if ((target - position.pixels).abs() < toleranceFor(position).distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: toleranceFor(position));
  }

  @override
  bool get allowImplicitScrolling => false;
}

class _Cards extends ConsumerWidget {
  const _Cards({required this.recents, required this.closing});

  final List<RecentApp> recents;
  final bool closing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Cards keep the proportions of the picture, which is the phone screen.
        const headerHeight = 44.0;
        final maxPreviewHeight = (constraints.maxHeight - headerHeight - 24).clamp(120.0, 900.0);
        final maxCardWidth = constraints.maxWidth * 0.66;
        final fallbackAspect = constraints.maxWidth / (constraints.maxHeight + 120);

        Size cardSize(RecentApp recent) {
          final image = recent.preview;
          final aspect = image == null ? fallbackAspect : image.width / image.height;
          var height = maxPreviewHeight;
          var width = height * aspect;
          if (width > maxCardWidth) {
            width = maxCardWidth;
            height = width / aspect;
          }
          return Size(width, height + headerHeight);
        }

        final sidePadding = ((constraints.maxWidth - cardSize(recents.first).width) / 2).clamp(12.0, 400.0);
        // Scroll offset that puts each card in the middle of the screen.
        final stops = <double>[];
        var offset = 0.0;
        for (final recent in recents) {
          stops.add(offset);
          offset += cardSize(recent).width + _cardGap;
        }
        return ListView.separated(
          // Newest on the right, older ones to the left, like Android.
          reverse: true,
          physics: _CardSnapPhysics(stops),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: sidePadding),
          itemCount: recents.length,
          separatorBuilder: (_, _) => const SizedBox(width: _cardGap),
          itemBuilder: (context, index) {
            final recent = recents[index];
            final size = cardSize(recent);
            return Align(
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: Dismissible(
                  key: ValueKey(recent.app),
                  direction: DismissDirection.up,
                  onDismissed: (_) => ref.read(recentAppsProvider.notifier).dismiss(recent.app),
                  child: AnimatedSlide(
                    offset: closing ? const Offset(0, -1.1) : Offset.zero,
                    duration: Duration(milliseconds: 260 + index * 50),
                    curve: Curves.easeInCubic,
                    child: AnimatedOpacity(
                      opacity: closing ? 0 : 1,
                      duration: Duration(milliseconds: 260 + index * 50),
                      child: _AppCard(recent: recent, headerHeight: headerHeight),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _AppCard extends ConsumerWidget {
  const _AppCard({required this.recent, required this.headerHeight});

  final RecentApp recent;
  final double headerHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = recent.preview;
    return Semantics(
      button: true,
      label: '${recent.app.title}, recent app',
      child: GestureDetector(
        onTap: () => ref.read(mobileNavProvider.notifier).launchApp(recent.app, recent.launch),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: headerHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Image.asset(recent.app.icon, width: 24, height: 24),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      recent.app.title,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white24),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 18)],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(21),
                    child: ColoredBox(
                      color: Colors.white,
                      child: image == null
                          ? null
                          : RawImage(image: image, fit: BoxFit.cover, alignment: Alignment.topCenter),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseAllButton extends StatelessWidget {
  const _CloseAllButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      child: const Text('Close all', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
    );
  }
}
