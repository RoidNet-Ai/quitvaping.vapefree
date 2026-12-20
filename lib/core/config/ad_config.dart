import 'dart:io';

import 'package:flutter/foundation.dart';

/// AdMob configuration. Real unit ids are used in release builds only;
/// debug and profile builds use Google's official test ids.
/// All five formats are used: banner, interstitial, app-open, native
/// (own MediaView factory) and rewarded.
class AdConfig {
  /// Off on web and under `flutter test`, where the SDK is unavailable.
  static final bool adsEnabled =
      !kIsWeb &&
      (Platform.isAndroid || Platform.isIOS) &&
      !Platform.environment.containsKey('FLUTTER_TEST');

  // App ids live in AndroidManifest.xml and Info.plist (SDK requirement).
  static const String admobAppIdAndroid =
      'ca-app-pub-1953373847953177~7700072095';
  static const String admobAppIdIos = 'ca-app-pub-1953373847953177~6195418734';

  static const String bannerAndroid = 'ca-app-pub-1953373847953177/5073908754';
  static const String interstitialAndroid =
      'ca-app-pub-1953373847953177/2447745410';
  static const String rewardedAndroid =
      'ca-app-pub-1953373847953177/3101130348';
  static const String nativeAndroid = 'ca-app-pub-1953373847953177/5321320760';
  static const String appOpenAndroid = 'ca-app-pub-1953373847953177/4802446014';

  static const String bannerIos = 'ca-app-pub-1953373847953177/3035223720';
  static const String interstitialIos =
      'ca-app-pub-1953373847953177/3626250667';
  static const String rewardedIos = 'ca-app-pub-1953373847953177/2313168996';
  static const String nativeIos = 'ca-app-pub-1953373847953177/7564340723';
  static const String appOpenIos = 'ca-app-pub-1953373847953177/1554621090';

  static String get bannerUnitId {
    if (!kReleaseMode) {
      return '';
    }
    return Platform.isIOS ? bannerIos : bannerAndroid;
  }

  static String get nativeUnitId {
    if (!kReleaseMode) {
      return '';
    }
    return Platform.isIOS ? nativeIos : nativeAndroid;
  }

  /// Proof builds (ADMOB_PROOF=true) may serve Google's public test units so the ad
  /// path can be proven end to end. Both terms are compile-time constants, so a
  /// release build cannot take this branch: it is compiled out.
  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  // Google's public test units. Reachable only through [proofMode]; nothing in a
  // release build can see them.
  static const String _proofInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _proofInterstitialIos =
      'ca-app-pub-3940256099942544/4411468910';
  static const String _proofAppOpenAndroid =
      'ca-app-pub-3940256099942544/9257395921';
  static const String _proofAppOpenIos =
      'ca-app-pub-3940256099942544/5575463023';
  static const String _proofRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _proofRewardedIos =
      'ca-app-pub-3940256099942544/1712485313';

  /// Full-screen placements: a real id in release, a test unit in a proof build,
  /// and empty otherwise so nothing is requested.
  static String get interstitialUnitId => _full(
    interstitialAndroid,
    interstitialIos,
    _proofInterstitialAndroid,
    _proofInterstitialIos,
  );

  static String get appOpenUnitId =>
      _full(appOpenAndroid, appOpenIos, _proofAppOpenAndroid, _proofAppOpenIos);

  static String get rewardedUnitId => _full(
    rewardedAndroid,
    rewardedIos,
    _proofRewardedAndroid,
    _proofRewardedIos,
  );

  static String _full(
    String android,
    String ios,
    String proofA,
    String proofI,
  ) {
    final isIos = Platform.isIOS;
    if (kReleaseMode) return isIos ? ios : android;
    if (!proofMode) return '';
    return isIos ? proofI : proofA;
  }

  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'PG';

  /// True only when a real unit id is configured for this build.
  /// No test id is ever used as a fallback: without a real unit the app
  /// shows no ads at all.
  static bool get isConfigured => bannerUnitId.isNotEmpty;
}
