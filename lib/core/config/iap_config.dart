/// Store product ids (Play Console / RevenueCat). Prices are never stored in
/// code: the paywall reads them from the store through RevenueCat.
class IAPConfig {
  static const String monthlyId = 'com.roidnet.quitvaping.pro_monthly';
  static const String yearlyId = 'com.roidnet.quitvaping.pro_yearly';
  static const String lifetimeId = 'com.roidnet.quitvaping.pro_lifetime';
  static const String removeAdsId = 'com.roidnet.quitvaping.remove_ads';

  static const Set<String> allProductIds = {
    monthlyId,
    yearlyId,
    lifetimeId,
    removeAdsId,
  };

  static const String premiumStatusKey = 'is_premium';
}
