import 'package:flutter/material.dart';
import 'package:portfolio/pages/mobile_ux/widgets/mobile_dialog.dart';

/// Asks before permanently deleting [count] photos.
Future<bool> confirmDeletePhotos(BuildContext context, int count) async {
  final confirmed = await showMobileDialog<bool>(
    context,
    title: count == 1 ? 'Delete this image?' : 'Delete $count images?',
    actions: const [MobileDialogAction('Cancel', false), MobileDialogAction('Delete', true)],
  );
  return confirmed == true;
}

/// Asks before deleting [count] albums together with their photos.
Future<bool> confirmDeleteAlbums(BuildContext context, int count) async {
  final confirmed = await showMobileDialog<bool>(
    context,
    title: count == 1 ? 'Delete this album and its images?' : 'Delete $count albums and their images?',
    actions: const [MobileDialogAction('Cancel', false), MobileDialogAction('Delete', true)],
  );
  return confirmed == true;
}
