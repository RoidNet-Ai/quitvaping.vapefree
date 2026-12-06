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
    // Collection stays off until consent is confirmed: see enableTelemetry.
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }
}

/// Ad diagnostics for the field: why a placement did or did not serve.
/// Non-fatal Crashlytics entries with the SDK error code/message, so a
/// no-fill on a real phone is visible in the console (never in the UI).
void logAdDiagnostics(String placement, String message) {
  debugPrint('ad_$placement: $message');
  if (!firebaseReady) return;
  try {
    FirebaseCrashlytics.instance.log('ad_$placement: $message');
    if (message.startsWith('failed')) {
      FirebaseCrashlytics.instance.recordError(
        Exception('ad_$placement $message'),
        null,
        reason: 'ad diagnostics',
        fatal: false,
      );
    }
  } catch (_) {}
}

/// Turns on anonymous analytics and crash reports. Call only after the user
/// consent form (UMP) has allowed it.
Future<void> enableTelemetry() async {
  if (!firebaseReady) return;
  try {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
    await FirebaseAnalytics.instance.logAppOpen();
  } catch (e) {
    debugPrint('Telemetry enable skipped: $e');
  }
}
