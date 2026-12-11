import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:portfolio/pages/web_ux/widgets/project_card.dart';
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
          const SizedBox(height: 40),
          AnimatedSize(
            alignment: .topCenter,
            duration: const Duration(milliseconds: 300),
            child: StaggeredGrid.count(
              crossAxisCount: context.isDesktop ? 3 : (context.isMobile ? 1 : 2),
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              children: [for (final project in visible) ProjectCard(project: project)],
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

class _ExpandButton extends StatelessWidget {
  const _ExpandButton({required this.isExpanded, required this.onPressed, this.fullWidth = false});

  final bool isExpanded;
  final VoidCallback onPressed;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const .fromLTRB(20, 12, 12, 12),
        minimumSize: fullWidth ? const Size.fromHeight(52) : null,
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: fullWidth ? .max : .min,
        mainAxisAlignment: .center,
        spacing: 8,
        children: [
          Text(isExpanded ? 'Collapse' : 'Expand'),
          AnimatedRotation(
            turns: isExpanded ? 0 : 0.5,
            duration: const Duration(milliseconds: 200),
            child: Icon(Icons.keyboard_arrow_up, color: Theme.of(context).primaryColor),
          ),
        ],
      ),
    );
  }
}
