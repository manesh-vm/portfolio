import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/pages/web_ux/web_section_id.dart';
import 'package:portfolio/pages/web_ux/widgets/glass_surface.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// Height reserved at the bottom of the page so content is never hidden behind
/// the floating [MobileBottomNav].
double mobileBottomNavClearance(BuildContext context) => MediaQuery.paddingOf(context).bottom + 96;

/// Floating glass navigation pill for phones. Highlights the section that is
/// currently on screen ([active]) and scrolls to a section when tapped.
class MobileBottomNav extends StatelessWidget {
  const MobileBottomNav({super.key, required this.active, required this.onNavigate});

  final ValueListenable<WebSectionId?> active;
  final OnNavigateToSection onNavigate;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final compact = context.isShortScreen;

    return Positioned(
      left: 16,
      right: 16,
      bottom: bottomInset + 12,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: GlassSurface(
            radius: 28,
            padding: const EdgeInsets.all(6),
            child: Material(
              type: MaterialType.transparency,
              child: ValueListenableBuilder<WebSectionId?>(
                valueListenable: active,
                builder: (context, current, _) => Row(
                  children: [
                    for (final section in WebSectionId.navItems)
                      Expanded(
                        child: _NavItem(
                          section: section,
                          selected: section == current,
                          compact: compact,
                          onTap: () => onNavigate(section),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.section, required this.selected, required this.compact, required this.onTap});

  final WebSectionId section;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? WebColors.accentDark : WebColors.muted;
    final label = section.label!;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            constraints: BoxConstraints(minHeight: compact ? 48 : 56),
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              // Fade the same hue in and out; animating from Colors.transparent (black)
              // would pass through a grey tint.
              color: WebColors.surfaceTint.withValues(alpha: selected ? 1 : 0),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(section.icon, size: 22, color: color),
                if (!compact) ...[
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
