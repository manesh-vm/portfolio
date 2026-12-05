import 'package:portfolio/utils/url_utils.dart';
import 'package:portfolio/data/models/models.dart';
import 'package:portfolio/utils/app_firebase_analytics.dart';

/// Opens the resume PDF in a new tab and records where it was opened from.
void openResume(Profile profile, {required String source}) {
  AppFirebaseAnalytics.logResumeOpen(source);
  CoreUtilsUrl.launch(profile.resumeUrl);
}
