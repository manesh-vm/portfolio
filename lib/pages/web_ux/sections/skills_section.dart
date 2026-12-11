import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:portfolio/pages/web_ux/widgets/reveal.dart';
import 'package:portfolio/pages/web_ux/widgets/section_header.dart';
import 'package:portfolio/pages/web_ux/widgets/skill_card.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "Technical Expertise": skill categories in a masonry grid.
class SkillsSection extends ConsumerWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skills = ref.watch(skillsProvider);
    final isMobile = context.isMobile;

    return Padding(
      padding: EdgeInsets.only(bottom: context.sectionSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: 'Technical Expertise'),
          const SizedBox(height: 32),
          StaggeredGrid.count(
            crossAxisCount: context.isDesktop ? 3 : (isMobile ? 1 : 2),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              for (final (i, category) in skills.indexed)
                Reveal(
                  delay: Duration(milliseconds: 60 * (i % 3)),
                  child: SkillCard(category: category, isMobile: isMobile),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
