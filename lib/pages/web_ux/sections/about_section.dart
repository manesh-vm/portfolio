import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/web_ux/widgets/section_header.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/theme/app_colors.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "About Me": bio paragraphs and key achievements. The profile photo lives in the hero.
class AboutSection extends ConsumerWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final bodyStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: context.isMobile ? 16 : 18);

    final aboutText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final para in profile.aboutMeParas)
          Padding(
            padding: const .only(bottom: 20),
            child: Text(para, style: bodyStyle),
          ),
      ],
    );
    final achievements = _KeyAchievements(items: profile.keyAchievements, textStyle: bodyStyle);

    return Padding(
      padding: EdgeInsets.only(bottom: context.sectionSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'About Me'),
          const SizedBox(height: 40),
          aboutText,
          achievements,
        ],
      ),
    );
  }
}

class _KeyAchievements extends StatelessWidget {
  const _KeyAchievements({required this.items, required this.textStyle});

  final List<String> items;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Text(
          'Key Achievements',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: AppColors.lightestSlate, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        for (final item in items)
          Padding(
            padding: const .only(bottom: 8.0),
            child: Row(
              crossAxisAlignment: .start,
              children: [
                const Icon(Icons.arrow_right, color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(item, style: textStyle)),
              ],
            ),
          ),
      ],
    );
  }
}
