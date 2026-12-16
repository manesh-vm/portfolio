import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/mobile_project_card.dart';
import 'package:portfolio/pages/mobile_ux/theme/mobile_theme.dart';
import 'package:portfolio/providers/portfolio_providers.dart';

class PortfolioSkillsView extends ConsumerStatefulWidget {
  const PortfolioSkillsView({super.key});

  @override
  ConsumerState<PortfolioSkillsView> createState() => _PortfolioSkillsViewState();
}

class _PortfolioSkillsViewState extends ConsumerState<PortfolioSkillsView> {
  late final PageController _pageController;
  int _currentProjectIndex = 0;

  @override
  void initState() {
    super.initState();
    // A peek of the next card hints that the carousel scrolls.
    _pageController = PageController(viewportFraction: 0.9);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectsProvider);
    final skills = ref.watch(skillsProvider);
    final scheme = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(MobileTheme.radiusSheet)),
        ),
        child: ListView(
          padding: const EdgeInsets.only(top: 20, bottom: MobileTheme.navClearance),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Featured Projects', style: titleStyle),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                // Each page is 90% of the carousel width; size the carousel to the
                // card being shown so every description is fully visible.
                final pageWidth = constraints.maxWidth * 0.9;
                final isLast = _currentProjectIndex == projects.length - 1;
                // The last card keeps a right margin, so it is slightly narrower.
                final height = MobileProjectCard.heightFor(
                  context,
                  projects[_currentProjectIndex],
                  isLast ? pageWidth - 14 : pageWidth,
                );
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  height: height,
                  child: PageView(
                    controller: _pageController,
                    padEnds: false,
                    onPageChanged: (i) => setState(() => _currentProjectIndex = i),
                    children: [
                      for (final (i, project) in projects.indexed)
                        Padding(
                          padding: EdgeInsets.only(left: 14, right: i == projects.length - 1 ? 14 : 0),
                          child: MobileProjectCard(project: project),
                        ),
                    ],
                  ),
                );
              },
            ),
            // The card keeps 24px below it for its shadow; pull the dots up into
            // that space (the shadow tail is faint) and give the height back below.
            Transform.translate(
              offset: const Offset(0, -12),
              child: _PageIndicator(
                count: projects.length,
                index: _currentProjectIndex,
                onTap: (i) => _pageController.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 380),
                  curve: MobileTheme.emphasized,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Technical Expertise', style: titleStyle),
            ),
            for (final category in skills)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: scheme.primary),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final skill in category.skills) _SkillChip(label: skill.label, asset: skill.assetPng),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Dots where the active one stretches into a pill.
class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.index, required this.onTap});

  final int count;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                height: 8,
                width: i == index ? 22 : 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: i == index ? scheme.primary : scheme.outlineVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SkillChip extends StatelessWidget {
  const _SkillChip({required this.label, required this.asset});

  final String label;
  final String? asset;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.fromLTRB(asset != null ? 6 : 12, 5, 12, 5),
      decoration: BoxDecoration(color: scheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (asset != null) ...[
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
              child: Image.asset(asset!, height: 14, width: 14, fit: BoxFit.contain),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(label, style: const TextStyle(fontSize: 12.5))),
        ],
      ),
    );
  }
}
