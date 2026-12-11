import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/pages/web_ux/web_section_id.dart';
import 'package:portfolio/theme/app_colors.dart';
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.lightNavy.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 8)),
                  ],
                ),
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
    final color = selected ? AppColors.accent : AppColors.slate;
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
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            constraints: BoxConstraints(minHeight: compact ? 48 : 56),
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: selected ? AppColors.accent.withValues(alpha: 0.14) : Colors.transparent,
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
