import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/pages/mobile_ux/apps/gallery/gallery_samples.dart';

void main() {
  test('every sample photo and its thumbnail exist on disk, and stay small', () {
    for (final sample in gallerySamples) {
      final full = File(sample.path);
      final thumb = File(thumbAssetPath(sample.url));
      expect(full.existsSync(), isTrue, reason: sample.path);
      expect(thumb.existsSync(), isTrue, reason: thumb.path);
      if (sample.path != wallpaperAssetPath) {
        expect(full.lengthSync(), lessThan(180 * 1024), reason: sample.path);
      }
      expect(thumb.lengthSync(), lessThan(40 * 1024), reason: thumb.path);
    }
  });
}
