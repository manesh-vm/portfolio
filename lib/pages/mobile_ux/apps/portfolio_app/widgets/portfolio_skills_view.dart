import 'package:flutter/material.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/mobile_project_card.dart';

class PortfolioSkillsView extends ConsumerStatefulWidget {
  const PortfolioSkillsView({super.key});

  @override
  ConsumerState<PortfolioSkillsView> createState() => _PortfolioSkillsViewState();
}

class _PortfolioSkillsViewState extends ConsumerState<PortfolioSkillsView> {
  late final PageController _pageController;
  late double _height;
  int _currentProjectIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _height = _textSize(ref.read(projectsProvider).first.description).height + 185;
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: .only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
              ),
              child: ListView(
                padding: const .symmetric(vertical: 16),
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Featured Projects', style: TextStyle(fontWeight: .bold)),
                  ),

                  Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: _height,
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: (i) {
                            setState(() {
                              _currentProjectIndex = i;
                              _height = _textSize(projects[i].description).height + 185;
                            });
                          },
                          children: projects.map((e) => MobileProjectCard(project: e)).toList(),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int i = 0; i < projects.length; i++)
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(50),
                                onTap: () {
                                  _pageController.animateToPage(
                                    i,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.linear,
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.all(4),
                                  height: 8,
                                  width: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _currentProjectIndex == i ? Colors.teal : Colors.black26,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Technical Expertise', style: TextStyle(fontWeight: .bold)),
                  ),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const .only(top: 12, left: 16, right: 16),
                    separatorBuilder: (context, _) => const Divider(color: Colors.black12, height: 20),
                    itemCount: skills.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(skills[index].title, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 14,
                            children: skills[index].skills
                                .map(
                                  (skill) => Container(
                                    padding: skill.assetPng != null
                                        ? const .fromLTRB(8, 4, 12, 4)
                                        : const .symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(borderRadius: .circular(6), color: Colors.grey.shade200),
                                    child: Row(
                                      mainAxisSize: .min,
                                      spacing: 6,
                                      children: [
                                        if (skill.assetPng != null)
                                          Container(
                                            padding: const .all(4),
                                            decoration: const BoxDecoration(shape: .circle, color: Colors.white),
                                            child: Image.asset(skill.assetPng!, height: 14, width: 14, fit: .contain),
                                          ),
                                        Flexible(child: Text(skill.label)),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Size _textSize(String text) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text),
      textDirection: .ltr,
    )..layout(minWidth: 0, maxWidth: 300);
    return textPainter.size;
  }
}
