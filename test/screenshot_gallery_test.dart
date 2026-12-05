import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/widgets/screenshot_gallery/screenshot_gallery.dart';

void main() {
  group('ProjectScreenshotsSection Tests', () {
    testWidgets('renders screenshots section with multiple screenshots', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProjectScreenshotsSection(
                screenshots: [
                  'assets/images/projects/screenshots/beinex-time-1.jpg',
                  'assets/images/projects/screenshots/beinex-time-2.jpg',
                ],
                projectTitle: 'Test Project',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Screenshots'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('renders single screenshot correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProjectScreenshotsSection(
                screenshots: ['assets/images/projects/screenshots/tamm-1.webp'],
                projectTitle: 'Single Project',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Screenshots'), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('empty screenshots returns SizedBox.shrink()', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProjectScreenshotsSection(screenshots: [], projectTitle: 'Empty Project'),
          ),
        ),
      );

      expect(find.text('Screenshots'), findsNothing);
    });

    testWidgets('tapping thumbnail opens ScreenshotViewerModal overlay', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProjectScreenshotsSection(
                screenshots: [
                  'assets/images/projects/screenshots/beinex-time-1.jpg',
                  'assets/images/projects/screenshots/beinex-time-2.jpg',
                ],
                projectTitle: 'Test Project',
              ),
            ),
          ),
        ),
      );

      // Find the first thumbnail by key
      final thumbnailFinder = find.byKey(const ValueKey('assets/images/projects/screenshots/beinex-time-1.jpg'));
      expect(thumbnailFinder, findsOneWidget);
      await tester.tap(thumbnailFinder);
      await tester.pumpAndSettle();

      // Verify modal is open
      expect(find.byType(ScreenshotViewerModal), findsOneWidget);
      expect(find.text('Test Project'), findsOneWidget);

      // Verify close button closes the modal
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(ScreenshotViewerModal), findsNothing);
    });

    testWidgets('can switch between images in ScreenshotViewerModal', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScreenshotViewerModal(
              screenshots: [
                'assets/images/projects/screenshots/bayaan-1.webp',
                'assets/images/projects/screenshots/bayaan-2.webp',
                'assets/images/projects/screenshots/bayaan-3.webp',
              ],
              initialIndex: 0,
              projectTitle: 'Bayaan App',
            ),
          ),
        ),
      );

      expect(find.byType(PageView), findsOneWidget);

      // Tap right arrow
      final rightArrow = find.byIcon(Icons.chevron_right_rounded);
      expect(rightArrow, findsOneWidget);
      await tester.tap(rightArrow);
      await tester.pumpAndSettle();

      // Test keyboard arrow navigation
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();

      expect(find.byType(ScreenshotViewerModal), findsOneWidget);
    });
  });
}
