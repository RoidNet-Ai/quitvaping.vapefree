import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../purchases/pro.dart';
import 'ad_banner.dart';

/// One native ad card in the lessons list: a neutral spot, away from the
/// SOS/craving flows. Hidden for Pro and remove-ads users.
class NativeLessonAd extends ConsumerStatefulWidget {
  const NativeLessonAd({super.key});

  @override
  ConsumerState<NativeLessonAd> createState() => _NativeLessonAdState();
}

class _NativeLessonAdState extends ConsumerState<NativeLessonAd> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (!AdConfig.adsEnabled) return;
    _loadAfterConsent();
  }

  /// Load only after the UMP consent flow has run and ads are allowed,
  /// mirroring the banner's guard in initAds.
  Future<void> _loadAfterConsent() async {
    try {
      await adsReady.future.timeout(
        const Duration(seconds: 25),
        onTimeout: () {},
      );
      if (!await ConsentInformation.instance.canRequestAds()) return;
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final ad = NativeAd(
      adUnitId: AdConfig.nativeUnitId,
      request: AdRequest(nonPersonalizedAds: adsNonPersonalized),
      // Own platform factory with a real MediaView for the main
      // image/video asset and a visible Ad badge (owner rule).
      factoryId: 'listTile',
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Native ad failed (${error.code}): ${error.message}');
          ad.dispose();
          if (mounted) setState(() => _failed = true);
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdConfig.adsEnabled ||
        _failed ||
        ref.watch(proProvider) ||
        ref.watch(noAdsProvider)) {
      return const SizedBox.shrink();
    }
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 300,
        width: double.infinity,
        child: AdWidget(ad: ad),
      ),
    );
  }
}
