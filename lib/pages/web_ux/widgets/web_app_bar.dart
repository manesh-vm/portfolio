import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/mobile_ux_page.dart';
import 'package:portfolio/pages/web_ux/web_section_id.dart';
import 'package:portfolio/pages/web_ux/widgets/nav_bar_item.dart';
import 'package:portfolio/pages/web_ux/widgets/view_mode_button.dart';
import 'package:portfolio/theme/app_colors.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/widgets/logo.dart';

/// Sticky top bar: inline nav links on desktop, a menu button on smaller screens.
class WebAppBar extends StatelessWidget {
  const WebAppBar({super.key, required this.onNavigate, required this.onLogoTap, required this.onMenuTap});

  final OnNavigateToSection onNavigate;
  final VoidCallback onLogoTap;
  final VoidCallback onMenuTap;

  void _openMobileView(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => const MobileUxPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(
          opacity: animation.drive(CurveTween(curve: Curves.linearToEaseOut)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobileViewButton = ViewModeButton(label: 'View As Mobile App', onPressed: () => _openMobileView(context));

    if (!context.isDesktop) {
      return AppBar(
        backgroundColor: AppColors.appBar,
        elevation: 0,
        leading: _LogoButton(size: 40, onTap: onLogoTap),
        actions: [
          mobileViewButton,
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Open navigation menu',
            onPressed: onMenuTap,
            icon: const Icon(Icons.menu, color: AppColors.accent),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 8),
      color: AppColors.appBar,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Material(
            color: Colors.transparent,
            child: _LogoButton(size: 50, onTap: onLogoTap, hero: true),
          ),
          Row(
            children: [
              for (final section in WebSectionId.navItems)
                NavBarItem(title: section.label!, onTap: () => onNavigate(section)),
              const SizedBox(width: 8),
              mobileViewButton,
            ],
          ),
        ],
      ),
    );
  }
}

class _LogoButton extends StatelessWidget {
  const _LogoButton({required this.size, required this.onTap, this.hero = false});

  final double size;
  final VoidCallback onTap;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final logo = Logo(size: size);
    return Semantics(
      button: true,
      label: 'Scroll to top',
      child: InkWell(
        borderRadius: .circular(100),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: hero ? Hero(tag: 'logo', child: logo) : logo,
        ),
      ),
    );
  }
}
