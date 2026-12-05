import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../config/ad_config.dart';
import '../firebase/firebase_init.dart';
import '../purchases/pro.dart';

/// True when ads must be non-personalized: on iOS the user declined (or
/// cannot grant) App Tracking Transparency.
bool _nonPersonalized = false;

/// iOS only: asks for tracking permission before the ads SDK starts.
Future<void> _askTracking() async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  var status = await AppTrackingTransparency.trackingAuthorizationStatus;
  if (status == TrackingStatus.notDetermined) {
    // The system prompt only shows once the app is active.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    status = await AppTrackingTransparency.requestTrackingAuthorization();
  }
  _nonPersonalized = status != TrackingStatus.authorized;
}

/// Initialises the Mobile Ads SDK. Safe to call when ads are disabled.
Future<void> initAds() async {
  if (!AdConfig.adsEnabled) return;
  try {
    // Ask for consent (UMP) first. Ads start only after this completes.
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        done.complete();
      },
      (_) => done.complete(),
    );
    await done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
    if (!await ConsentInformation.instance.canRequestAds()) return;
    await enableTelemetry();
    await _askTracking();
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        maxAdContentRating: AdConfig.maxAdContentRating,
        tagForChildDirectedTreatment: AdConfig.tagForChildDirectedTreatment
            ? TagForChildDirectedTreatment.yes
            : TagForChildDirectedTreatment.unspecified,
      ),
    );
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint('Ads init skipped: $e');
  }
}

/// Adaptive anchored banner. Collapses to zero height until an ad loads.
class AdBanner extends ConsumerStatefulWidget {
  const AdBanner({super.key});

  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner> {
  BannerAd? _ad;
  int? _width;
  // Retry a failed banner: 30 s, 60 s, then every 5 min, five retries max.
  static const _backoff = [
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(minutes: 5),
    Duration(minutes: 5),
    Duration(minutes: 5),
  ];
  int _attempts = 0;
  Timer? _retryTimer;

  Future<void> _load(int width) async {
    _width = width;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;
    final ad = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: size,
      request: AdRequest(nonPersonalizedAds: _nonPersonalized),
      listener: BannerAdListener(
        onAdLoaded: (_) => mounted ? setState(() {}) : null,
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed ({error.code}): {error.message}');
          ad.dispose();
          if (mounted) setState(() => _ad = null);
          if (mounted && _attempts < _backoff.length) {
            _retryTimer?.cancel();
            _retryTimer = Timer(_backoff[_attempts++], () {
              if (!mounted) return;
              final w = _width;
              if (w != null) _load(w);
            });
          }
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdConfig.adsEnabled ||
        ref.watch(proProvider) ||
        ref.watch(noAdsProvider)) {
      return const SizedBox.shrink();
    }
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (_width != width) _load(width);
    final ad = _ad;
    return SizedBox(
      height: ad == null ? 0 : ad.size.height.toDouble(),
      width: double.infinity,
      child: ad == null ? null : AdWidget(ad: ad),
    );
  }
}
