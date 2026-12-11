import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/mobile_ux_page.dart';
import 'package:portfolio/pages/web_ux/web_section_id.dart';
import 'package:portfolio/pages/web_ux/widgets/glass_surface.dart';
import 'package:portfolio/pages/web_ux/widgets/nav_links.dart';
import 'package:portfolio/pages/web_ux/widgets/view_mode_button.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/widgets/logo.dart';

/// Floating glass pill at the top of the page: logo, section links and the
/// view-mode switch. The link for the section on screen ([active]) is tinted.
class WebAppBar extends StatelessWidget {
  const WebAppBar({super.key, required this.onNavigate, required this.onLogoTap, required this.active});

  final OnNavigateToSection onNavigate;
  final VoidCallback onLogoTap;
  final ValueListenable<WebSectionId?> active;

  /// Vertical space the bar occupies, so the page can start below it.
  static double height(BuildContext context) => MediaQuery.paddingOf(context).top + (context.isMobile ? 68 : 84);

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
    final mobileViewButton = ViewModeButton(
      label: context.isDesktop ? 'View As Mobile App' : 'View as app',
      compact: !context.isDesktop,
      onPressed: () => _openMobileView(context),
    );
    final phone = context.isMobile;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        phone ? 12 : 20,
        MediaQuery.paddingOf(context).top + (phone ? 10 : 16),
        phone ? 12 : 20,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: GlassSurface(
            padding: EdgeInsets.fromLTRB(phone ? 4 : 8, 4, phone ? 6 : 10, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Material(
                  color: Colors.transparent,
                  child: _LogoButton(size: phone ? 32 : 38, onTap: onLogoTap, hero: !phone),
                ),
                Row(
                  children: [
                    if (!phone) NavLinks(active: active, onNavigate: onNavigate),
                    if (!phone) const SizedBox(width: 8),
                    mobileViewButton,
                  ],
                ),
              ],
            ),
          ),
        ),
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
