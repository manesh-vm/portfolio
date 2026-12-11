import 'package:flutter/material.dart';
import 'package:portfolio/theme/web_style.dart';

/// Top-bar link. The tinted pill behind the selected link is drawn (and
/// animated) by [NavLinks], so this only changes its text colour.
class NavBarItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool selected;

  const NavBarItem({super.key, required this.title, required this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(WebStyle.pillRadius),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: AnimatedDefaultTextStyle(
          duration: WebStyle.fast,
          style: WebStyle.mono(
            size: 13,
            color: selected ? WebColors.accentDark : WebColors.body,
            weight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
          child: Text(title),
        ),
      ),
    );
  }
}
