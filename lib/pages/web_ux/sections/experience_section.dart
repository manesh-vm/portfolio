import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/web_ux/widgets/experience_card.dart';
import 'package:portfolio/pages/web_ux/widgets/reveal.dart';
import 'package:portfolio/pages/web_ux/widgets/section_header.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "Where I've Worked": a vertical timeline with one card per role.
class ExperienceSection extends ConsumerWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final experience = ref.watch(experienceProvider);
    final railGap = context.isMobile ? 14.0 : 24.0;

    return Padding(
      padding: EdgeInsets.only(bottom: context.sectionSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: "Where I've Worked"),
          const SizedBox(height: 32),
          for (final (i, exp) in experience.indexed)
            // Stack (not IntrinsicHeight) so the rail follows the card's real height.
            Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 16 + railGap, bottom: i == experience.length - 1 ? 0 : 20),
                  child: Reveal(child: ExperienceCard(experience: exp)),
                ),
                Positioned(
                  left: 0,
                  top: 30,
                  bottom: i == experience.length - 1 ? null : -28,
                  child: ExcludeSemantics(
                    child: _Rail(isFirst: i == 0, isLast: i == experience.length - 1),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Timeline rail: a node on the first line of the card and a line to the next.
class _Rail extends StatelessWidget {
  const _Rail({required this.isFirst, required this.isLast});

  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      child: Column(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: isFirst ? WebColors.accent : WebColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: WebColors.accent, width: 3),
              boxShadow: isFirst ? [BoxShadow(color: WebColors.accent.withValues(alpha: 0.3), blurRadius: 12)] : null,
            ),
          ),
          if (!isLast)
            Expanded(
              child: Container(
                width: 2,
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [WebColors.accent.withValues(alpha: 0.45), WebColors.mint.withValues(alpha: 0.2)],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
