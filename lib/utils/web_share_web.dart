import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Opens the browser's share sheet with a title, a description and a link.
Future<void> shareLink({required String title, required String text, required String url}) async {
  try {
    await web.window.navigator.share(web.ShareData(title: title, text: text, url: url)).toDart;
  } catch (_) {
    // Cancelled, or this browser has no share sheet.
  }
}
