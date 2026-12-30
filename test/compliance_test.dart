import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The fleet standard, checked at build time.
///
/// Ads are non-personalised, App Tracking Transparency is never requested, the
/// privacy manifest declares no tracking, no debug or proof switch can be
/// reached in a release build, and Google's test ad units appear in exactly one
/// place: the proof path, which a release build cannot compile in.
void main() {
  /// Comments are not code: a doc comment that mentions AdRequest or a test id
  /// must not turn the guard red.
  String stripComments(String s) {
    final noBlock = s.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
    return noBlock
        .split('\n')
        .map((l) {
          final i = l.indexOf('//');
          return i >= 0 ? l.substring(0, i) : l;
        })
        .join('\n');
  }

  test('ads and tracking standard', () {
    final offenders = <String>[];

    final lib = Directory('lib');
    if (lib.existsSync()) {
      for (final f in lib.listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        final t = stripComments(f.readAsStringSync());
        if (t.contains('requestTrackingAuthorization') ||
            t.contains('AppTrackingTransparency') ||
            t.contains('app_tracking_transparency')) {
          offenders.add('${f.path}: App Tracking Transparency');
        }
        for (final m in RegExp(r'AdRequest\(([^()]*)\)').allMatches(t)) {
          if (!m.group(1)!.contains('nonPersonalizedAds: true')) {
            offenders.add('${f.path}: AdRequest without nonPersonalizedAds: true');
          }
        }
        if (RegExp(r'ca-app-pub-3940256099942544/\d+').hasMatch(t)) {
          final isProofHome = f.path.endsWith('ad_config.dart') &&
              t.contains("bool.fromEnvironment('ADMOB_PROOF')") &&
              t.contains('!kReleaseMode');
          if (!isProofHome) {
            offenders.add('${f.path}: Google test ad unit outside the proof path');
          }
        }
        if (t.contains('ADMOB_PROOF') && !t.contains('!kReleaseMode')) {
          offenders.add('${f.path}: a proof flag that a release build can reach');
        }
        if (RegExp(r'fromEnvironment\(\s*[\x27"]CAPTURE_MODE[\x27"]\s*\)')
            .hasMatch(t) && !t.contains('!kReleaseMode')) {
          offenders.add('${f.path}: a capture flag that a release build can reach');
        }
      }
    }

    // Only an app that shows ads has to carry an AdMob app id at all.
    final pubspec = File('pubspec.yaml');
    final showsAds = pubspec.existsSync() &&
        pubspec.readAsStringSync().contains('google_mobile_ads');

    final androidManifest = File('android/app/src/main/AndroidManifest.xml');
    final gradle = File('android/app/build.gradle.kts');
    final gradleCode = gradle.existsSync() ? stripComments(gradle.readAsStringSync()) : '';
    if (showsAds && androidManifest.existsSync()) {
      final m = androidManifest.readAsStringSync();
      if (m.contains('ca-app-pub-3940256099942544')) {
        offenders.add('android/app/src/main/AndroidManifest.xml: Google test app id '
            'as APPLICATION_ID');
      }
      if (m.contains(r'${admobAppId}') &&
          !gradleCode.contains('manifestPlaceholders["admobAppId"]')) {
        offenders.add('android/app/build.gradle.kts: the manifest asks for admobAppId '
            'but the gradle never supplies it');
      }
    }
    if (showsAds && gradle.existsSync()) {
      // A rejection filter or a release guard may name the test publisher; a
      // fallback may not. That is the shape that shipped in sixty-four apps.
      final fallback = RegExp(r'\?\:\s*"ca-app-pub-3940256099942544~');
      if (fallback.hasMatch(gradleCode)) {
        final releaseGuarded = gradleCode.contains('gradle.startParameter.taskNames') &&
            gradleCode.contains('contains("Release"');
        if (!releaseGuarded) {
          offenders.add('android/app/build.gradle.kts: Google test app id as the '
              'fallback for the AdMob app id');
        }
      }
    }

    final plist = File('ios/Runner/Info.plist');
    if (plist.existsSync() && plist.readAsStringSync().contains('NSUserTrackingUsageDescription')) {
      offenders.add('ios/Runner/Info.plist: NSUserTrackingUsageDescription');
    }

    final manifest = File('ios/Runner/PrivacyInfo.xcprivacy');
    if (manifest.existsSync()) {
      final m = manifest.readAsStringSync();
      if (RegExp(r'<key>NSPrivacyTracking</key>\s*<true\s*/>').hasMatch(m)) {
        offenders.add('PrivacyInfo.xcprivacy: NSPrivacyTracking true');
      }
      if (m.contains('NSPrivacyAccessedAPICategoryFileTimestamp')) {
        offenders.add('PrivacyInfo.xcprivacy: FileTimestamp declared, no app reads timestamps');
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('no ATT anywhere: plugin, localized text, manifest, back-to-exit', () {
    final offenders = <String>[];
    final pubspec = File('pubspec.yaml').readAsStringSync();
    if (pubspec.contains('app_tracking_transparency')) {
      offenders.add('pubspec.yaml: app_tracking_transparency plugin present');
    }
    final runner = Directory('ios/Runner');
    if (runner.existsSync()) {
      for (final f in runner.listSync(recursive: true).whereType<File>()) {
        if (f.path.endsWith('InfoPlist.strings') &&
            f.readAsStringSync().contains('NSUserTrackingUsageDescription')) {
          offenders.add('${f.path}: NSUserTrackingUsageDescription');
        }
      }
    }
    final manifest = File('ios/Runner/PrivacyInfo.xcprivacy');
    if (manifest.existsSync()) {
      final m = manifest.readAsStringSync();
      final types =
          RegExp(r'<key>NSPrivacyCollectedDataType</key>').allMatches(m).length;
      if (types != 9) {
        offenders.add('PrivacyInfo.xcprivacy: $types collected types, want 9');
      }
      final linked = RegExp(
              r'<key>NSPrivacyCollectedDataTypeLinked</key>\s*<true\s*/>')
          .hasMatch(m);
      final tracking = RegExp(
              r'<key>NSPrivacyCollectedDataTypeTracking</key>\s*<true\s*/>')
          .hasMatch(m);
      if (linked || tracking) {
        offenders.add('PrivacyInfo.xcprivacy: a type is Linked or Tracking');
      }
      final domains = RegExp(
              r'<key>NSPrivacyTrackingDomains</key>\s*<array>([\s\S]*?)</array>')
          .firstMatch(m);
      if (domains != null && domains.group(1)!.contains('<string>')) {
        offenders.add('PrivacyInfo.xcprivacy: tracking domains not empty');
      }
    }
    // Android back on home = double-press to exit (Muhammad, 2026-12-29).
    final app = File('lib/app.dart');
    if (app.existsSync()) {
      final src = app.readAsStringSync();
      if (!src.contains('PopScope') ||
          !src.contains('pressBackAgain') ||
          !src.contains('Duration(seconds: 2)')) {
        offenders.add('lib/app.dart: double-back-to-exit guard missing');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('exact product ids shipped + direct fallback (Apple 2.1b)', () {
    final src =
        File('lib/core/purchases/purchase_service.dart').readAsStringSync();
    for (final id in [
      'com.roidnet.quitvaping.pro_weekly',
      'com.roidnet.quitvaping.pro_monthly',
      'com.roidnet.quitvaping.pro_yearly',
      'com.roidnet.quitvaping.pro_yearly_welcome',
      'com.roidnet.quitvaping.pro_lifetime',
      'com.roidnet.quitvaping.remove_ads',
    ]) {
      expect(src, contains(id), reason: 'missing product id $id');
    }
    expect(src, contains('Purchases.getProducts'));
    expect(src, contains('_ensureStarted'));
  });
}
