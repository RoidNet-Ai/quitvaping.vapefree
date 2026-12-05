import 'dart:io';

import 'package:flutter/foundation.dart';

/// AdMob configuration. Real unit ids are used in release builds only;
/// debug and profile builds use Google's official test ids.
/// Only the banner format is used by the UI. The other unit ids are kept so
/// adding a format later is a code change in one place.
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

  // Google sample ids for debug builds.
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testNativeAndroid =
      'ca-app-pub-3940256099942544/2247696110';
  static const String _testNativeIos =
      'ca-app-pub-3940256099942544/3986624511';

  static String get bannerUnitId {
    if (!kReleaseMode) {
      return Platform.isIOS ? _testBannerIos : _testBannerAndroid;
    }
    return Platform.isIOS ? bannerIos : bannerAndroid;
  }

  static String get nativeUnitId {
    if (!kReleaseMode) {
      return Platform.isIOS ? _testNativeIos : _testNativeAndroid;
    }
    return Platform.isIOS ? nativeIos : nativeAndroid;
  }

  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'PG';
}
