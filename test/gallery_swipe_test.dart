import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:portfolio/main.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_photo_preview_screen.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/widgets/photo_thumbnail_strip.dart';
import 'package:portfolio/theme/app_colors.dart';

Future<void> _pumpPreview(WidgetTester tester, {int count = 8, int initial = 0}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer();
  addTearDown(container.dispose);
  for (var i = 0; i < count; i++) {
    container.read(capturedPhotosProvider.notifier).add('http://localhost/$i.png');
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        scrollBehavior: appScrollBehavior,
        home: GalleryPhotoPreviewScreen(initialIndex: initial),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Advances animations frame by frame (pumpAndSettle never ends with spinners on screen).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

double _page(WidgetTester tester) {
  final view = tester.widget<PageView>(
    find.descendant(of: find.byType(PhotoViewGallery), matching: find.byType(PageView)),
  );
  return view.controller!.page!;
}

Finder _thumb(int i) => find.bySemanticsLabel('Show photo ${i + 1}');

/// Like testWidgets, but ignores NetworkImage load errors (no network in tests)
/// and restores FlutterError.onError before the framework's end-of-test check.
void _test(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (_) {};
    try {
      await body(tester);
    } finally {
      FlutterError.onError = onError;
    }
  });
}

void main() {
  _test('mouse drag pages the gallery and strip follows, centered and highlighted', (tester) async {
    await _pumpPreview(tester);
    expect(_page(tester), 0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PhotoViewGallery)),
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(-300, 0));
    await gesture.up();
    await _settle(tester);
    expect(_page(tester), 1);

    // Swipe a few more pages, then check the selected thumb is centered.
    for (var i = 0; i < 3; i++) {
      final g = await tester.startGesture(
        tester.getCenter(find.byType(PhotoViewGallery)),
        kind: PointerDeviceKind.mouse,
      );
      await g.moveBy(const Offset(-300, 0));
      await g.up();
      await _settle(tester);
    }
    expect(_page(tester), 4);
    final stripCenter = tester.getCenter(find.byType(PhotoThumbnailStrip)).dx;
    expect(tester.getCenter(_thumb(4)).dx, closeTo(stripCenter, 1));
  });

  _test('tapping a thumbnail opens that photo and highlights it', (tester) async {
    await _pumpPreview(tester);
    await tester.tap(_thumb(3));
    await _settle(tester);
    expect(_page(tester), 3);

    final stripCenter = tester.getCenter(find.byType(PhotoThumbnailStrip)).dx;
    expect(tester.getCenter(_thumb(3)).dx, closeTo(stripCenter, 1));

    BoxDecoration deco(int i) =>
        tester
                .widget<AnimatedContainer>(find.descendant(of: _thumb(i), matching: find.byType(AnimatedContainer)))
                .decoration!
            as BoxDecoration;
    expect((deco(3).border! as Border).top.color, AppColors.accent);
    expect((deco(2).border! as Border).top.color, isNot(AppColors.accent));
  });

  _test('delete asks for confirmation first', (tester) async {
    await _pumpPreview(tester, count: 3);
    final container = ProviderScope.containerOf(tester.element(find.byType(GalleryPhotoPreviewScreen)));

    await tester.tap(find.byTooltip('Delete'));
    await _settle(tester);
    expect(find.text('Delete photo?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await _settle(tester);
    expect(container.read(capturedPhotosProvider).length, 3);

    await tester.tap(find.byTooltip('Delete'));
    await _settle(tester);
    await tester.tap(find.text('Delete'));
    await _settle(tester);
    expect(container.read(capturedPhotosProvider).length, 2);
  });
}
