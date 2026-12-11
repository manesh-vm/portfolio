import 'package:portfolio/data/content/profile_content.dart';
import 'package:portfolio/utils/seo.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:portfolio/providers/router_provider.dart';
import 'package:portfolio/theme/app_colors.dart';
import 'package:portfolio/utils/app_firebase_analytics.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  usePathUrlStrategy();

  // Analytics must not delay first paint: start it in the background.
  // Events logged before it is ready wait for it (see AppFirebaseAnalytics).
  AppFirebaseAnalytics.initialize();

  runApp(const ProviderScope(child: PortfolioWebApp()));
}

class PortfolioWebApp extends ConsumerWidget {
  const PortfolioWebApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: Seo.homeTitle(profileContent),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.navy,
        canvasColor: AppColors.navy,
        primaryColor: AppColors.accent,
        useMaterial3: true,
      ),
      themeMode: .dark,
      scrollBehavior: appScrollBehavior,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

/// Lets mouse and trackpad drag scrollables (PageView, photo galleries) on the
/// web, where Flutter only allows touch dragging by default.
const appScrollBehavior = _AppScrollBehavior();

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
