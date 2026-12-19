import 'package:flutter/foundation.dart';

/// Firebase is not configured in this app: it ships no google-services.json and
/// no GoogleService-Info.plist, so there is nothing to start and nothing to
/// report to. The calls stay, so the app reads the same way everywhere, and
/// they do nothing.

/// Always false: there is no Firebase project in this build.
bool firebaseReady = false;

/// Kept so the startup path is unchanged; does nothing without a project.
Future<void> initFirebase() async {
  debugPrint('Firebase: no project in this build, reporting off');
}

/// Ad diagnostics stay visible in the debug log, which is where a field build
/// can read them without a console.
void logAdDiagnostics(String placement, String message) {
  debugPrint('ad_$placement: $message');
}

/// Telemetry cannot be enabled when there is nowhere to send it.
Future<void> enableTelemetry() async {}
