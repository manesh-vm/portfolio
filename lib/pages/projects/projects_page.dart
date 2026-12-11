import 'package:flutter/material.dart';
import 'package:portfolio/data/content/profile_content.dart';
import 'package:portfolio/utils/seo.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/pages/projects/widgets/project_details.dart';
import 'package:portfolio/pages/projects/widgets/project_top_bar.dart';
import 'package:portfolio/pages/web_ux/widgets/pastel_mesh.dart';
import 'package:portfolio/providers/portfolio_providers.dart';
import 'package:portfolio/theme/web_style.dart';
import 'package:portfolio/utils/app_firebase_analytics.dart';
import 'package:portfolio/utils/breakpoints.dart';
import 'package:portfolio/widgets/fade_in.dart';
import 'package:portfolio/widgets/web_footer.dart';
import 'package:portfolio/widgets/web_theme.dart';

/// Deep-linkable project page (`/p/:project`).
class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key, this.project});

  /// Project slug from the URL; legacy slugs are resolved by the repository.
  final String? project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(projectProvider(project));

    // Scoped theme for the web experience.
    return WebTheme(
      child: Scaffold(body: item == null ? const SizedBox.shrink() : ProjectsPageLayout(project: item)),
    );
  }
}

class ProjectsPageLayout extends StatefulWidget {
  const ProjectsPageLayout({super.key, required this.project});

  final ProjectItem project;

  @override
  State<ProjectsPageLayout> createState() => _ProjectsPageLayoutState();
}

class _ProjectsPageLayoutState extends State<ProjectsPageLayout> {
  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => AppFirebaseAnalytics.logScreenViewEvent('ProjectsPage-${widget.project.title}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Title(
      title: Seo.projectTitle(profileContent, widget.project),
      color: WebColors.background,
      child: Stack(
        children: [
          const Positioned.fill(child: PastelMesh()),
          FadeIn(
            delay: 200,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                context.pageHorizontalPadding,
                ProjectTopBar.height(context),
                context.pageHorizontalPadding,
                0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ProjectDetails(project: widget.project),
                      const WebFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Positioned(top: 0, left: 0, right: 0, child: ProjectTopBar()),
        ],
      ),
    );
  }
}
