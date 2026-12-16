import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_style.dart';

/// Bottom tabs of the Gallery (Pictures and Albums), plain and flat like One UI:
/// the selected tab has a filled icon and a bold label, the others are grey outlines.
class GalleryTabBar extends StatelessWidget {
  const GalleryTabBar({super.key, required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: GalleryColors.background,
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            _Tab(
              label: 'Pictures',
              icon: Icons.image_outlined,
              selectedIcon: Icons.image,
              selected: selectedIndex == 0,
              onTap: () => onSelected(0),
            ),
            _Tab(
              label: 'Albums',
              icon: Icons.collections_bookmark_outlined,
              selectedIcon: Icons.collections_bookmark,
              selected: selectedIndex == 1,
              onTap: () => onSelected(1),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? GalleryColors.ink : GalleryColors.tabInactive;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? selectedIcon : icon, size: 24, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
