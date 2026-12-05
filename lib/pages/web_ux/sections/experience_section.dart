import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/web_ux/widgets/experience_card.dart';
import 'package:portfolio/pages/web_ux/widgets/section_header.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "Where I've Worked": one card per role.
class ExperienceSection extends ConsumerWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final experience = ref.watch(experienceProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: context.sectionSpacing),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          const SectionHeader(title: "Where I've Worked"),
          const SizedBox(height: 40),
          for (final exp in experience) ExperienceCard(experience: exp),
        ],
      ),
    );
  }
}
