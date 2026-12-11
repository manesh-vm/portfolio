import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/mobile_recent_apps_screen.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';

/// Fake Android 3-button navigation bar: recents, home, back.
class MobileNavigationBar extends ConsumerWidget {
  const MobileNavigationBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.read(mobileNavProvider.notifier);

    return SizedBox(
      height: MobileMetrics.navigationBarHeight,
      child: Row(
        mainAxisAlignment: .spaceEvenly,
        children: [
          IconButton(
            style: IconButton.styleFrom(minimumSize: const Size(56, 36)),
            tooltip: 'Recent apps',
            onPressed: () {
              if (nav.currentScreen.widget is MobileRecentApps) {
                nav.pop();
              } else {
                nav.push(const MobileRecentApps());
              }
            },
            icon: const Icon(Icons.square_outlined, color: Colors.white70, size: 22),
          ),
          IconButton(
            style: IconButton.styleFrom(minimumSize: const Size(56, 36)),
            tooltip: 'Home',
            onPressed: nav.reset,
            icon: const Icon(Icons.circle_outlined, color: Colors.white70, size: 22),
          ),
          IconButton(
            style: IconButton.styleFrom(minimumSize: const Size(56, 36)),
            tooltip: 'Back',
            onPressed: nav.back,
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white70, size: 22),
          ),
        ],
      ),
    );
  }
}
