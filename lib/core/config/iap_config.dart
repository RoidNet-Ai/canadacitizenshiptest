/// In-app purchase configuration (RevenueCat). Nothing is created in any store or
/// in RevenueCat yet. Product ids and prices below are the plan; the paywall reads
/// whatever the current offering returns, so they can change without an app update.
///
/// Public SDK keys are passed at build time, never committed:
///   --dart-define=IAP_ENABLED=true
///   --dart-define=REVENUECAT_KEY_ANDROID=... --dart-define=REVENUECAT_KEY_IOS=...
class IAPConfig {
  static const String entitlementId = 'pro';

  static const String weekId = 'com.roidnet.canadacitizenshiptest.pass_1week';
  static const String monthId = 'com.roidnet.canadacitizenshiptest.pass_1month';
  static const String lifetimeId =
      'com.roidnet.canadacitizenshiptest.pro_lifetime';

  /// Discounted lifetime product, sold only through the "welcome" offering.
  static const String lifetimeWelcomeId =
      'com.roidnet.canadacitizenshiptest.pro_lifetime_welcome';
  static const Set<String> allProductIds = {
    weekId,
    monthId,
    lifetimeId,
    lifetimeWelcomeId,
  };

  /// Products that grant Pro for good.
  static const Set<String> lifetimeIds = {lifetimeId, lifetimeWelcomeId};

  /// Access length of each non-renewing pass. Stores do not expire these, so the
  /// app computes the end date from the purchase date.
  static const Map<String, int> passDays = {weekId: 7, monthId: 30};

  /// RevenueCat offering ids. "default" is the current offering; "welcome" is the
  /// one-time discount offering shown when the first paywall is closed.
  static const String welcomeOffering = 'welcome';

  /// Planned price points (CAD). Reference only, never shown to users.
  static const double plannedWeekCad = 4.99;
  static const double plannedMonthCad = 9.99;
  static const double plannedLifetimeCad = 29.99;

  /// Free Test Day mock tests per day without Pro (only when IAP is on).
  static const int freeMocksPerDay = 1;

  static const String keyAndroid = String.fromEnvironment(
    'REVENUECAT_KEY_ANDROID',
  );
  static const String keyIos = String.fromEnvironment('REVENUECAT_KEY_IOS');

  static const String proLifetimeKey = 'pro_lifetime';
  static const String proUntilKey = 'pro_until_ms';
  static const String welcomeShownKey = 'welcome_offer_shown';
  static const String resultsPaywallKey = 'results_paywall_shown';
  static const String mockDayKey = 'mock_day';
  static const String mockCountKey = 'mock_count';
}
