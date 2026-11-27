/// Subscription hook points. IAP is disabled in this build
/// (AppConfig.iapEnabled); wire RevenueCat / billing product IDs here.
class IAPConfig {
  static const String monthlyId = 'canadacitizenship.monthly';
  static const String yearlyId = 'canadacitizenship.yearly';

  static const Set<String> allProductIds = {monthlyId, yearlyId};
}
