/// Ad hook points. Ads stay off unless a build passes --dart-define=ADS_ENABLED=true
/// and real unit ids. Ad unit ids are not secrets but are not created yet.
///   --dart-define=ADMOB_BANNER_ANDROID=... (and _IOS, INTERSTITIAL_ANDROID, _IOS)
/// The AdMob app id lives in AndroidManifest.xml / Info.plist (Google sample ids
/// are in place until the real ones exist).
class AdConfig {
  static const String bannerAndroid = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
  );
  static const String bannerIos = String.fromEnvironment('ADMOB_BANNER_IOS');
  static const String interstitialAndroid = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ANDROID',
  );
  static const String interstitialIos = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_IOS',
  );

  static const String maxAdContentRating = 'G';

  /// Show an interstitial after every Nth finished practice round, never after
  /// the first one and never during a mock test.
  static const int interstitialEveryNRounds = 3;
  static const Duration interstitialMinGap = Duration(minutes: 3);

  /// True only when a real unit id is configured for this build.
  /// No test id is ever used as a fallback: without a real unit id every
  /// placement stays off and advertising is switched off entirely.
  static bool get isConfigured => bannerAndroid.isNotEmpty || bannerIos.isNotEmpty;
}
