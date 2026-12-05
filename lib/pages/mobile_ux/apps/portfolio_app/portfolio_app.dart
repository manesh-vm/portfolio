import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/portfolio_contact_view.dart';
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
    _pageController?.animateToPage(index, duration: const Duration(milliseconds: 250), curve: Curves.linear);
  }

  @override
  void initState() {
    super.initState();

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
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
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
              : Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xff174c5e), Color(0xff1e6577)]),
                  ),
                  child: Column(
                    children: [
                      ValueListenableBuilder(
                        valueListenable: _currentIndex,
                        builder: (context, value, _) {
                          return AnimatedSize(
                            duration: const Duration(milliseconds: 250),
                            reverseDuration: const Duration(milliseconds: 250),
                            child: value == 2
                                ? const SizedBox()
                                : InkWell(
                                    onTap: () {
                                      _switchPage(2);
                                    },
                                    child: const ProfileBar(),
                                  ),
                          );
                        },
                      ),
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          children: _pages,
                          onPageChanged: (index) {
                            _currentIndex.value = index;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        bottomNavigationBar: _pageController == null
            ? null
            : ValueListenableBuilder(
                valueListenable: _currentIndex,
                builder: (context, value, _) {
                  return NavigationBar(
                    selectedIndex: _currentIndex.value,
                    onDestinationSelected: _switchPage,
                    backgroundColor: const Color(0xFFF0F4F8),
                    surfaceTintColor: Colors.transparent,
                    indicatorColor: Colors.teal.shade100,
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.work_outline),
                        selectedIcon: Icon(Icons.work),
                        label: 'Experience',
                      ),
                      NavigationDestination(icon: Icon(Icons.code), selectedIcon: Icon(Icons.code), label: 'Work'),
                      NavigationDestination(
                        icon: Icon(Icons.mail_outline),
                        selectedIcon: Icon(Icons.mail),
                        label: 'Contact',
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
