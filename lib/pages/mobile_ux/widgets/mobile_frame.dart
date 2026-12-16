import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/portfolio_app.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/state/phone_app.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_screen_host.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Phone bezel wrapping the simulated device. Auto-opens the Portfolio app
/// shortly after the home screen appears.
class MobileFrame extends ConsumerStatefulWidget {
  const MobileFrame({super.key});

  @override
  ConsumerState<MobileFrame> createState() => _MobileFrameState();
}

class _MobileFrameState extends ConsumerState<MobileFrame> {
  Timer? _autoOpenTimer;

  @override
  void initState() {
    super.initState();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      _autoOpenTimer = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        final nav = ref.read(mobileNavProvider.notifier);
        // Only when nothing else has been opened yet.
        if (ref.read(mobileNavProvider).length == 1) nav.launchApp(PhoneApp.portfolio, const PortfolioApp());
      });
    });
  }

  @override
  void dispose() {
    _autoOpenTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The device is a fixed 372x750 canvas; scale it down to fit small or short viewports
    // (e.g. a real phone) instead of overflowing.
    // Fill the available area so the scaled device stays centred at every width.
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: .center,
          children: [
            const SizedBox(width: 2),
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(38),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.55),
                    blurRadius: 40,
                    spreadRadius: 2,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              width: 372,
              height: 750,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(36)),
                child: ClipRRect(borderRadius: BorderRadius.circular(32), child: const MobileScreenHost()),
              ),
            ),
            SizedBox(
              width: 2,
              height: 700,
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  Container(
                    height: 100,
                    width: 2,
                    margin: const .only(left: .3),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: const .only(topRight: .circular(2), bottomRight: .circular(2)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    height: 40,
                    width: 2,
                    margin: const .only(left: .3),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: const .only(topRight: .circular(2), bottomRight: .circular(2)),
                    ),
                  ),
                  const Spacer(flex: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
