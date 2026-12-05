import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/portfolio_app.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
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
        if (mounted) ref.read(mobileNavProvider.notifier).push(const PortfolioApp(), keepAlive: true);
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
    return Row(
      mainAxisAlignment: .center,
      children: [
        const SizedBox(width: 2),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 20, spreadRadius: 5)],
          ),
          width: 340,
          height: 750,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(22)),
            child: ClipRRect(borderRadius: BorderRadius.circular(18), child: const MobileScreenHost()),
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
    );
  }
}
