import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/web_ux/widgets/glass_card.dart';
import 'package:portfolio/pages/web_ux/widgets/reveal.dart';
import 'package:portfolio/pages/web_ux/widgets/section_header.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "About Me": a bento pair with the bio on one card and key achievements on the other.
class AboutSection extends ConsumerWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final bodyStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: context.isMobile ? 16 : 18);
    final pad = EdgeInsets.all(context.isMobile ? 22 : 32);

    final bio = GlassCard(
      padding: pad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, para) in profile.aboutMeParas.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: i == profile.aboutMeParas.length - 1 ? 0 : 18),
              child: Text(para, style: bodyStyle),
            ),
        ],
      ),
    );
    final achievements = GlassCard(
      padding: pad,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEEF0FF), Color(0xFFE6FAF5)],
      ),
      child: _KeyAchievements(items: profile.keyAchievements, textStyle: bodyStyle?.copyWith(fontSize: 15.5)),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: context.sectionSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'About Me'),
          const SizedBox(height: 32),
          Reveal(
            child: context.isDesktop
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 1, child: bio),
                        const SizedBox(width: 20),
                        Expanded(flex: 1, child: achievements),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [bio, const SizedBox(height: 16), achievements],
                  ),
          ),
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text('Key Achievements', style: WebStyle.display(size: 20))),
        const SizedBox(height: 16),
        for (final (i, item) in items.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.only(top: 1),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: WebColors.accent, shape: BoxShape.circle),
                  child: ExcludeSemantics(
                    child: Text(
                      '${i + 1}',
                      style: WebStyle.mono(size: 12, color: Colors.white, weight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(item, style: textStyle)),
              ],
            ),
          ),
      ],
    );
  }
}
