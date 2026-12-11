import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:portfolio/pages/web_ux/widgets/project_card.dart';
import 'package:portfolio/pages/web_ux/widgets/reveal.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/pages/web_ux/widgets/section_header.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/providers/projects_expanded_provider.dart';
import 'package:portfolio/utils/breakpoints.dart';

/// "Some Things I've Built": project grid that expands to show every project.
class ProjectsSection extends ConsumerWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final isExpanded = ref.watch(projectsExpandedProvider);
    final visible = isExpanded ? projects : projects.take(collapsedProjectCount);
    final canExpand = projects.length > collapsedProjectCount;

    return Padding(
      padding: EdgeInsets.only(bottom: context.sectionSpacing),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          const SectionHeader(title: "Some Things I've Built"),
          const SizedBox(height: 32),
          AnimatedSize(
            alignment: .topCenter,
            duration: const Duration(milliseconds: 300),
            child: StaggeredGrid.count(
              // Desktop uses 6 columns so the featured project spans the full row
              // and the rest pair up in halves; tablet 2 columns; phone 1.
              crossAxisCount: context.isDesktop ? 6 : (context.isMobile ? 1 : 2),
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              children: [
                for (final (i, project) in visible.indexed)
                  StaggeredGridTile.fit(
                    key: ValueKey(project.title),
                    crossAxisCellCount: _span(context, i),
                    child: Reveal(
                      delay: Duration(milliseconds: i == 0 ? 0 : 80 * (i % 2)),
                      child: ProjectCard(project: project, featured: i == 0 && !context.isMobile),
                    ),
                  ),
              ],
            ),
          ),
          if (canExpand)
            Padding(
              padding: EdgeInsets.only(top: context.isMobile ? 28 : 50),
              child: Center(
                child: _ExpandButton(
                  isExpanded: isExpanded,
                  fullWidth: context.isMobile,
                  onPressed: ref.read(projectsExpandedProvider.notifier).toggle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

int _span(BuildContext context, int index) {
  if (context.isMobile) return 1;
  if (context.isDesktop) return index == 0 ? 6 : 3;
  return index == 0 ? 2 : 1;
}

class _ExpandButton extends StatelessWidget {
  const _ExpandButton({required this.isExpanded, required this.onPressed, this.fullWidth = false});

  final bool isExpanded;
  final VoidCallback onPressed;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.fromLTRB(24, 14, 16, 14),
        minimumSize: fullWidth ? const Size.fromHeight(54) : null,
        backgroundColor: WebColors.ink,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          Text(isExpanded ? 'Show fewer' : 'Show all projects'),
          AnimatedRotation(
            turns: isExpanded ? 0 : 0.5,
            duration: const Duration(milliseconds: 200),
            child: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
