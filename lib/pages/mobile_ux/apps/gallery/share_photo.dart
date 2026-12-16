import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_snackbar.dart';

/// Sharing is not part of this phone preview, so it says so in the phone's snackbar.
void shareGalleryPhoto(WidgetRef ref) {
  ref.read(mobileSnackbarProvider.notifier).show("This image can't be shared");
}
