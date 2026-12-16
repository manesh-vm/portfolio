import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/state/recent_apps_provider.dart';
import 'package:portfolio/pages/mobile_ux/widgets/animated_mobile_nav_stack.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_navigation_bar.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_snackbar_host.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_status_bar.dart';

/// The phone's screen: animated back stack, status bar overlay and nav bar.
class MobileScreenHost extends ConsumerWidget {
  const MobileScreenHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Theme(
      data: ThemeData(useMaterial3: true),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Own Navigator so dialogs and sheets open inside the phone's screen, not over the whole page.
                // Screens call showDialog / showModalBottomSheet with useRootNavigator: false.
                Navigator(
                  onGenerateRoute: (_) => PageRouteBuilder<void>(
                    pageBuilder: (context, _, _) => Consumer(
                      builder: (context, ref, _) => AnimatedMobileNavStack(
                        stack: ref.watch(mobileNavProvider),
                        background: [
                          for (final recent in ref.watch(recentAppsProvider))
                            for (final entry in recent.entries)
                              if (entry.keepAlive || identical(entry, recent.entries.last)) entry,
                        ],
                      ),
                    ),
                  ),
                ),
                const MobileStatusBar(),
                const MobileSnackbarHost(),
              ],
            ),
          ),
          const MobileNavigationBar(),
        ],
      ),
    );
  }
}
