import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_app.dart';
import 'package:portfolio/pages/mobile_ux/apps/portfolio_app/portfolio_app.dart';
import 'package:portfolio/pages/mobile_ux/mobile_home_screen.dart';
import 'package:portfolio/pages/mobile_ux/mobile_recent_apps_screen.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_nav_controller.dart';
import 'package:portfolio/pages/mobile_ux/state/phone_app.dart';
import 'package:portfolio/pages/mobile_ux/state/recent_apps_provider.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_screen_host.dart';

void main() {
  Future<ProviderContainer> pumpPhone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    container.listen(mobileNavProvider, (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: MobileScreenHost())),
      ),
    );
    await tester.pump();
    return container;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('an opened app appears in Recent apps and comes back as it was left', (tester) async {
    final container = await pumpPhone(tester);
    container.read(mobileNavProvider.notifier).launchApp(PhoneApp.gallery, const GalleryApp());
    await settle(tester);

    // Leave the Pictures tab so a restored app is recognisable.
    await tester.tap(find.bySemanticsLabel('Albums'));
    await settle(tester);
    expect(find.text('All albums'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Home'));
    await settle(tester);
    expect(container.read(mobileNavProvider).single.widget, isA<MobileHomeScreen>());
    expect(container.read(recentAppsProvider).map((r) => r.app), [PhoneApp.gallery]);

    await tester.tap(find.bySemanticsLabel('Recent apps'));
    await settle(tester);
    expect(container.read(mobileNavProvider).last.widget, isA<MobileRecentApps>());
    expect(find.bySemanticsLabel('Gallery, recent app'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Gallery, recent app'));
    await settle(tester);
    expect(container.read(mobileNavProvider).last.widget, isA<GalleryApp>());
    expect(find.text('All albums'), findsOneWidget, reason: 'the Albums tab is still selected');
    expect(container.read(recentAppsProvider), isEmpty);
  });

  testWidgets('the Recent apps button returns to the open app', (tester) async {
    final container = await pumpPhone(tester);
    container.read(mobileNavProvider.notifier).launchApp(PhoneApp.gallery, const GalleryApp());
    await settle(tester);

    await tester.tap(find.bySemanticsLabel('Recent apps'));
    await settle(tester);
    expect(container.read(mobileNavProvider).last.widget, isA<MobileRecentApps>());

    await tester.tap(find.bySemanticsLabel('Recent apps'));
    await settle(tester);
    expect(container.read(mobileNavProvider).last.widget, isA<GalleryApp>());
  });

  testWidgets('apps can be swiped away, and Close all clears the list', (tester) async {
    final container = await pumpPhone(tester);
    final nav = container.read(mobileNavProvider.notifier);
    nav.launchApp(PhoneApp.gallery, const GalleryApp());
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Home'));
    await settle(tester);
    nav.launchApp(PhoneApp.portfolio, const PortfolioApp());
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Recent apps'));
    await settle(tester);
    expect(container.read(recentAppsProvider).map((r) => r.app), [PhoneApp.portfolio, PhoneApp.gallery]);

    // Older apps are to the left, so bring Gallery into view first.
    await tester.drag(find.byType(ListView), const Offset(300, 0));
    await settle(tester);
    await tester.drag(find.bySemanticsLabel('Gallery, recent app'), const Offset(0, -500));
    await settle(tester);
    expect(container.read(recentAppsProvider).map((r) => r.app), [PhoneApp.portfolio]);

    await tester.tap(find.text('Close all'));
    await settle(tester);
    expect(container.read(recentAppsProvider), isEmpty);
    expect(find.text('No recently used apps'), findsOneWidget);
  });

  testWidgets('back from an app\'s first screen goes home and keeps the app in Recent apps', (tester) async {
    final container = await pumpPhone(tester);
    container.read(mobileNavProvider.notifier).launchApp(PhoneApp.gallery, const GalleryApp());
    await settle(tester);

    container.read(mobileNavProvider.notifier).back();
    await settle(tester);
    expect(container.read(mobileNavProvider).single.widget, isA<MobileHomeScreen>());
    expect(container.read(recentAppsProvider).map((r) => r.app), [PhoneApp.gallery]);
  });
}
