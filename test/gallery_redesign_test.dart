import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/captured_photos_provider.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_app.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';

void main() {
  test('groupPhotosByDay groups newest day first with relative labels', () {
    final now = DateTime(2026, 12, 16, 10);
    final photos = ['a', 'b', 'c', 'd'];
    final meta = {
      'a': PhotoMeta(takenAt: DateTime(2026, 12, 10, 9)),
      'b': PhotoMeta(takenAt: DateTime(2026, 12, 15, 9)),
      'c': PhotoMeta(takenAt: DateTime(2026, 12, 16, 8)),
      'd': PhotoMeta(takenAt: DateTime(2026, 12, 16, 9)),
    };
    final sections = groupPhotosByDay(photos, meta, now: now);
    expect(sections.map((s) => s.label), ['Today', 'Yesterday', '10 Dec']);
    expect(sections.first.indexes, [3, 2]);
    expect(sections.last.indexes, [0]);
  });

  test('groupPhotosByDay can filter to favourites', () {
    final meta = {
      'a': PhotoMeta(takenAt: DateTime(2026, 12, 16), favorite: true),
      'b': PhotoMeta(takenAt: DateTime(2026, 12, 16)),
    };
    final sections = groupPhotosByDay(['a', 'b'], meta, now: DateTime(2026, 12, 16), include: (u) => meta[u]!.favorite);
    expect(sections.single.indexes, [0]);
  });

  Future<ProviderContainer> pump(WidgetTester tester, {int count = 3, List<GallerySample> samples = const []}) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [samplePhotosProvider.overrideWithValue(samples)]);
    addTearDown(container.dispose);
    for (var i = 0; i < count; i++) {
      container.read(capturedPhotosProvider.notifier).add('http://localhost/$i.png');
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: GalleryApp(initialTab: 0)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    return container;
  }

  testWidgets('long press starts selection and shows the count', (tester) async {
    await pump(tester);
    expect(find.text('Today'), findsOneWidget);
    await tester.longPress(find.bySemanticsLabel('Photo 1'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Photo 2'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('2 selected'), findsOneWidget);
  });

  testWidgets('albums tab shows Camera with the photo count', (tester) async {
    await pump(tester, count: 3);
    await tester.tap(find.bySemanticsLabel('Albums'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('Camera album, 3 photos'), findsOneWidget);
  });

  testWidgets('favorites album appears once a photo is favourited', (tester) async {
    final container = await pump(tester, count: 2);
    container.read(photoMetaProvider.notifier).toggleFavorite('http://localhost/0.png');
    await tester.tap(find.bySemanticsLabel('Albums'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('Favorites album, 1 photo'), findsOneWidget);
  });

  testWidgets('wallpaper is listed in its own album, apart from Camera', (tester) async {
    await pump(tester, count: 0, samples: const [currentWallpaperSample]);
    await tester.tap(find.bySemanticsLabel('Albums'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('Wallpaper album, 1 photo'), findsOneWidget);
    expect(find.textContaining('Camera'), findsNothing);
  });

  testWidgets('albums tab has the three-dot Select menu and picks albums', (tester) async {
    await pump(tester, count: 3);
    await tester.tap(find.bySemanticsLabel('Albums'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byTooltip('More options'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Select'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Select items'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Camera album, 3 photos'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1 selected'), findsOneWidget);
    expect(find.bySemanticsLabel('Delete'), findsOneWidget);
  });

  testWidgets('three-dot menu offers Select, which shows the Select items header', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('More options'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Select'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Select items'), findsOneWidget);
  });

  group('sample library', () {
    List<String> album(ProviderContainer c, GalleryAlbum a) => c.read(albumPhotosProvider(a));

    ProviderContainer make() {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      return container;
    }

    test('albums hold the planned number of photos', () {
      final c = make();
      expect(album(c, GalleryAlbum.camera), hasLength(10));
      expect(album(c, GalleryAlbum.wallpaper), hasLength(4));
      expect(album(c, GalleryAlbum.uae), hasLength(6));
      expect(album(c, GalleryAlbum.kerala), hasLength(4));
      expect(album(c, GalleryAlbum.favorites), hasLength(6));
    });

    test('the current wallpaper is in the Wallpaper album', () {
      expect(album(make(), GalleryAlbum.wallpaper), contains(wallpaperPhoto));
    });

    test('there are photos from today and yesterday', () {
      final c = make();
      final photos = c.read(galleryPhotosProvider);
      final sections = groupPhotosByDay(photos, c.read(photoMetaProvider));
      expect(sections.map((s) => s.label), containsAll(['Today', 'Yesterday']));
    });

    test('photos taken with the camera join the Camera album', () {
      final c = make();
      c.read(capturedPhotosProvider.notifier).add('http://localhost/new.png');
      expect(album(c, GalleryAlbum.camera), hasLength(11));
      expect(album(c, GalleryAlbum.camera).last, 'http://localhost/new.png');
    });

    test('deleting a sample photo updates its album and favourites', () {
      final c = make();
      final favorite = album(c, GalleryAlbum.favorites).first;
      c.read(capturedPhotosProvider.notifier).remove(favorite);
      expect(album(c, GalleryAlbum.favorites), hasLength(5));
      expect(c.read(galleryPhotosProvider), isNot(contains(favorite)));
    });

    test('every sample has a thumbnail path next to its full image', () {
      expect(thumbAssetPath(wallpaperPhoto), 'assets/gallery/app/gallery/wallpaper/thumbs/current.webp');
      expect(
        thumbAssetPath('asset:assets/gallery/app/gallery/camera/glass_tower.webp'),
        'assets/gallery/app/gallery/camera/thumbs/glass_tower.webp',
      );
    });
  });
}
