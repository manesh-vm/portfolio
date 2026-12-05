import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/web_ux/web_section_id.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/theme/app_colors.dart';

/// End drawer used on tablet / phone widths instead of inline nav links.
class WebNavDrawer extends ConsumerWidget {
  const WebNavDrawer({super.key, required this.onNavigate});

  final OnNavigateToSection onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(profileProvider.select((p) => p.name));

    return Drawer(
      backgroundColor: AppColors.lightNavy,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const .fromLTRB(16, 30, 16, 16),
            decoration: const BoxDecoration(color: AppColors.navy),
            child: Column(
              spacing: 12,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: Image.asset(
                      'assets/images/profile_image.png',
                      height: 80,
                      width: 80,
                      cacheWidth: 240,
                      semanticLabel: 'Photo of $name',
                    ),
                  ),
                ),
                Text(name),
              ],
            ),
          ),
          for (final section in WebSectionId.navItems)
            ListTile(
              leading: Icon(section.icon, color: AppColors.lightestSlate, size: 20),
              title: Text(section.label!, style: const TextStyle(color: AppColors.lightestSlate, fontSize: 16)),
              onTap: () => onNavigate(section),
            ),
        ],
      ),
    );
  }
}
