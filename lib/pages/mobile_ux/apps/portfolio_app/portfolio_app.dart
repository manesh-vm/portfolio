import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/pages/mobile_ux/utils/status_bar_style.dart';
import 'package:flutter/scheduler.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/floating_nav_bar.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/portfolio_contact_view.dart';
import 'package:portfolio/pages/mobile_ux/theme/mobile_theme.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/portfolio_experience_view.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/portfolio_skills_view.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/profile_bar.dart';
import 'package:portfolio/pages/mobile_ux/utils/mobile_metrics.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PortfolioApp extends ConsumerStatefulWidget {
  const PortfolioApp({super.key});

  @override
  ConsumerState<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends ConsumerState<PortfolioApp> {
  final List<Widget> _pages = [
    const PortfolioExperienceView(),
    const PortfolioSkillsView(),
    const PortfolioContactView(),
  ];

  final ValueNotifier<int> _currentIndex = ValueNotifier(0);
  PageController? _pageController;

  void _switchPage(int index) {
    _currentIndex.value = index;
    _pageController?.animateToPage(index, duration: const Duration(milliseconds: 380), curve: MobileTheme.emphasized);
  }

  @override
  void initState() {
    super.initState();

    claimStatusIcons(this, dark: true);
    ref.read(mobileNavProvider.notifier).setOnBackFor(widget, () {
      if (_currentIndex.value != 0) {
        _switchPage(0);
        return false;
      }
      return true;
    });

    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _pageController = PageController(initialPage: 0, keepPage: true);
          setState(() {});
        }
      });
    });
  }

  @override
  void dispose() {
    releaseStatusIcons(this);
    _pageController?.dispose();
    super.dispose();
  }

  static const _items = [
    FloatingNavItem(label: 'Experience', icon: Icons.work_outline_rounded, selectedIcon: Icons.work_rounded),
    FloatingNavItem(label: 'Work', icon: Icons.code_rounded, selectedIcon: Icons.code_rounded),
    FloatingNavItem(label: 'Contact', icon: Icons.mail_outline_rounded, selectedIcon: Icons.mail_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: MobileTheme.data(),
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _pageController == null
              ? Center(
                  child: Padding(
                    padding: const .only(top: MobileMetrics.statusBarHeight),
                    child: ClipRRect(
                      borderRadius: .circular(20),
                      child: Image.asset('assets/images/app_icons/app-icon-portfolio.png', width: 100, height: 100),
                    ),
                  ),
                )
              : Stack(
                  children: [
                    const _HeaderBackground(),
                    Column(
                      children: [
                        ValueListenableBuilder(
                          valueListenable: _currentIndex,
                          builder: (context, value, _) {
                            return AnimatedSize(
                              duration: const Duration(milliseconds: 300),
                              curve: MobileTheme.emphasized,
                              child: value == 2
                                  ? const SizedBox(width: double.infinity)
                                  : InkWell(onTap: () => _switchPage(2), child: const ProfileBar()),
                            );
                          },
                        ),
                        Expanded(
                          child: PageView(
                            controller: _pageController,
                            children: [for (final page in _pages) _KeepAlive(child: page)],
                            onPageChanged: (index) {
                              _currentIndex.value = index;
                            },
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 12,
                      child: ValueListenableBuilder(
                        valueListenable: _currentIndex,
                        builder: (context, value, _) =>
                            FloatingNavBar(items: _items, selectedIndex: value, onSelected: _switchPage),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Pale indigo gradient with two soft tonal blobs behind the header.
class _HeaderBackground extends StatelessWidget {
  const _HeaderBackground();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [MobileTheme.headerDark, MobileTheme.headerLight],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(top: -50, right: -40, child: _blob(180, WebColors.accent, 0.16)),
            Positioned(top: 120, left: -70, child: _blob(160, WebColors.mint, 0.18)),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color color, double alpha) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: alpha),
    ),
  );
}

/// Keeps a tab's state (scroll position, expanded cards, carousel page) alive
/// while it is off screen in the PageView.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
