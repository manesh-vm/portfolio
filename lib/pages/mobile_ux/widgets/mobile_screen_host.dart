import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/widgets/animated_mobile_nav_stack.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_navigation_bar.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_snackbar_host.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_status_bar.dart';

/// The phone's screen: animated back stack, status bar overlay and nav bar.
class MobileScreenHost extends ConsumerWidget {
  const MobileScreenHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stack = ref.watch(mobileNavProvider);

    return Theme(
      data: ThemeData(useMaterial3: true),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                AnimatedMobileNavStack(stack: stack),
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
