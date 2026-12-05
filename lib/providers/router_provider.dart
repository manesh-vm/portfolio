import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/pages/projects/projects_page.dart';
import 'package:portfolio/pages/web_ux/web_ux_page.dart';
import 'package:portfolio/providers/portfolio_providers.dart';

/// App router, created once per [ProviderScope] (not on every rebuild).
final routerProvider = Provider<GoRouter>((ref) {
  final repository = ref.watch(portfolioRepositoryProvider);

  final router = GoRouter(
    errorBuilder: (context, state) => const WebUxPage(),
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const WebUxPage(),
        routes: [
          GoRoute(
            path: 'p/:project',
            // Unknown projects fall back to home; legacy slugs are resolved by the page.
            redirect: (context, state) => repository.projectByKey(state.pathParameters['project']) == null ? '/' : null,
            builder: (context, state) => ProjectsPage(project: state.pathParameters['project']),
          ),
          // Legacy short links shared before the `/p/` prefix existed.
          for (final legacy in ['beinex-time', 'beinex-engage'])
            GoRoute(
              path: legacy,
              builder: (context, state) => const ProjectsPage(project: 'beinex-engage'),
            ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
