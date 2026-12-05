import 'package:url_launcher/url_launcher.dart';

class CoreUtilsUrl {
  static Future<void> launch(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }
}
