import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/portfolio_app.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/widgets/portfolio_skills_view.dart';
import 'package:portfolio/pages/mobile_ux/mobile_home_screen.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_snackbar.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_screen_host.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_screenshot_viewer.dart';
import 'package:portfolio/pages/projects/projects_page.dart';
import 'package:portfolio/widgets/screenshot_gallery/screenshot_gallery.dart';

/// Container with the auto-disposed mobile nav kept alive for the whole test.
ProviderContainer _createContainer() {
  final container = ProviderContainer();
  container.listen(mobileNavProvider, (_, _) {});
  addTearDown(container.dispose);
  return container;
}

void main() {
  testWidgets('ProjectsPage renders project details and screenshots', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ProjectsPage(project: 'beinex-time')),
      ),
    );

    // Advance the FadeIn delay and layout timers
    await tester.pump(const Duration(milliseconds: 1000));

    // Legacy slug resolves; title and screenshots are rendered
    expect(find.text('Beinex Engage'), findsOneWidget);
    expect(find.text('Screenshots'), findsOneWidget);
    expect(find.byType(ProjectScreenshotsSection), findsOneWidget);
  });

  testWidgets('PortfolioSkillsView shows screenshot count pill and opens MobileScreenshotViewerScreen', (
    WidgetTester tester,
  ) async {
    final container = _createContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SizedBox(width: 340, height: 700, child: PortfolioSkillsView())),
      ),
    );

    expect(find.text('5'), findsOneWidget);
    expect(find.text('Preview'), findsNothing);

    await tester.tap(find.text('5'));
    await tester.pump();

    expect(container.read(mobileNavProvider).last.widget, isA<MobileScreenshotViewerScreen>());
  });

  testWidgets('Mobile back button returns PortfolioApp to home tab before popping', (WidgetTester tester) async {
    final container = _createContainer();
    container.read(mobileNavProvider.notifier).push(const PortfolioApp());

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SizedBox(width: 340, height: 750, child: MobileScreenHost())),
      ),
    );

    // Wait for PortfolioApp 1s splash delay to finish
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();

    // Switch to Work tab
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioSkillsView), findsOneWidget);

    // First back press: navigates back to Experience (home) tab, stays in PortfolioApp
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(container.read(mobileNavProvider).last.widget, isA<PortfolioApp>());

    // Second back press from Experience tab: pops PortfolioApp back to MobileHomeScreen
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(container.read(mobileNavProvider).last.widget, isA<MobileHomeScreen>());
  });

  testWidgets('Phone snackbar shows inside the device, auto-hides and can be dismissed', (WidgetTester tester) async {
    final container = _createContainer();
    container.listen(mobileSnackbarProvider, (_, _) {});

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SizedBox(width: 340, height: 750, child: MobileScreenHost())),
      ),
    );

    container.read(mobileSnackbarProvider.notifier).show('Copied to clipboard');
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(of: find.byType(MobileScreenHost), matching: find.text('Copied to clipboard')),
      findsOneWidget,
    );

    // Auto-hides after the timeout.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Copied to clipboard'), findsNothing);

    // Dismiss action hides it immediately.
    container.read(mobileSnackbarProvider.notifier).show('Copied to clipboard');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Dismiss'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Copied to clipboard'), findsNothing);
  });
}
