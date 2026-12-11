import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:portfolio/pages/mobile_ux/utils/app_time.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_frame.dart';
import 'package:portfolio/utils/app_firebase_analytics.dart';
import 'package:portfolio/widgets/fade_in.dart';
import 'package:portfolio/widgets/logo.dart';
import 'package:portfolio/pages/web_ux/widgets/view_mode_button.dart';
import 'package:portfolio/pages/web_ux/widgets/pastel_mesh.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/breakpoints.dart';

class MobileUxPage extends ConsumerStatefulWidget {
  const MobileUxPage({super.key});

  @override
  ConsumerState<MobileUxPage> createState() => _MobileUxPageState();
}

class _MobileUxPageState extends ConsumerState<MobileUxPage> {
  @override
  void initState() {
    super.initState();

    AppTime.start();

    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await AppFirebaseAnalytics.logScreenViewEvent('MobileUXPage');
    });
  }

  @override
  void dispose() {
    AppTime.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;

    final hasNestedScreen = ref.watch(mobileNavProvider.select((stack) => stack.length > 2));

    // Browser/system back pops the simulated phone's stack before leaving the page.
    return PopScope(
      canPop: !hasNestedScreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && hasNestedScreen) ref.read(mobileNavProvider.notifier).back();
      },
      child: Scaffold(
        backgroundColor: WebColors.background,
        appBar: isDesktop
            ? null
            : AppBar(
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                leading: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Hero(tag: 'logo', child: Logo(size: 40)),
                ),
                actions: [Padding(padding: const EdgeInsets.only(right: 8.0), child: _mobileViewButton())],
              ),
        body: Stack(
          children: [
            const Positioned.fill(child: PastelMesh()),
            SafeArea(
              child: Column(
                children: [
                  if (isDesktop)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Hero(tag: 'logo', child: Logo(size: 50)),
                          ),
                          _mobileViewButton(),
                        ],
                      ),
                    ),
                  const Expanded(
                    child: FadeIn(
                      child: Padding(padding: .fromLTRB(12, 8, 12, 16), child: MobileFrame()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mobileViewButton() =>
      ViewModeButton(label: 'Return to Web View', onPressed: () => Navigator.of(context).pop());
}
