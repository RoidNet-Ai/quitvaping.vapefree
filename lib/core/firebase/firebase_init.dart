import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// True once Firebase started. Everything that needs Firebase checks this,
/// so the app still runs when the config file is missing (tests, forks).
bool firebaseReady = false;

/// Starts Firebase, Crashlytics and Analytics. Never throws.
Future<void> initFirebase() async {
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );
    await FirebaseAnalytics.instance.logAppOpen();
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }
}
