import 'dart:developer';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:portfolio/firebase_options.dart';

/// Thin wrapper around Firebase Analytics.
///
/// * Initialised lazily and off the critical path, so it never blocks first paint.
/// * Collection is disabled on every host except production (localhost, previews).
/// * All calls swallow errors: analytics must never break the UI.
abstract final class AppFirebaseAnalytics {
  static const String productionHost = 'portfolio.weyem.in';

  static Future<bool>? _ready;

  /// True in debug builds, or when the page is opened with `?debug_analytics=1`.
  /// Events then carry `debug_mode`, so they show up in GA4 DebugView on the live site.
  static final bool debugMode = kDebugMode || Uri.base.queryParameters['debug_analytics'] == '1';

  /// Starts Firebase once; later calls return the same future.
  /// Completes with `false` if Firebase could not be initialised.
  static Future<bool> initialize() => _ready ??= _initialize();

  static Future<bool> _initialize() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      if (Uri.base.host != productionHost) {
        await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
        log('${Uri.base.host} - analytics disabled');
      }
      if (debugMode) log('analytics debug mode on');
      return true;
    } catch (e) {
      log('Firebase init error: $e');
      return false;
    }
  }

  /// Logs that the resume was opened; [source] says where from (e.g. `hero`, `mobile_contact`).
  static Future<void> logResumeOpen(String source) => _logEvent('resume_open', {'source': source});

  static Future<void> _logEvent(String name, Map<String, Object> parameters) async {
    if (!await initialize()) return;
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: {...parameters, if (debugMode) 'debug_mode': 1},
      );
    } catch (e) {
      log('FirebaseAnalytics log error: $e');
    }
  }

  static Future<void> logScreenViewEvent(String screen) async {
    if (!await initialize()) return;
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: 'page_view',
        parameters: {'page_title': screen, 'page_location': Uri.base.toString(), if (debugMode) 'debug_mode': 1},
      );
    } catch (e) {
      log('FirebaseAnalytics log error: $e');
    }
  }
}
