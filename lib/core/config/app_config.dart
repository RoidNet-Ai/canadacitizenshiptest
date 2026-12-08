/// Unified app configuration. App metadata and external links live here;
/// nothing is hardcoded elsewhere.
class AppConfig {
  static const String appName = 'Canadian Citizenship Test Prep';
  static const String shortName = 'Citizen Prep';
  static const String packageName = 'com.roidnet.canadacitizenshiptest';

  static String get packageSuffix =>
      packageName.replaceFirst('com.roidnet.', '');

  // Feature flags (hooks ready; no live third-party keys in this build).
  // Off unless a build opts in: --dart-define=ADS_ENABLED=true / IAP_ENABLED=true.
  static const bool adsEnabled = bool.fromEnvironment('ADS_ENABLED');
  static const bool iapEnabled = bool.fromEnvironment('IAP_ENABLED');

  /// True only in builds that ship google-services.json (CI fetches it from
  /// the shared Firebase project): --dart-define=FIREBASE_ENABLED=true.
  static const bool firebaseEnabled = bool.fromEnvironment('FIREBASE_ENABLED');

  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';

  static const String supportEmail = 'info@roidnet.com';
  static const String developerName = 'RoidNet';

  // Set once the App Store listing exists; the update dialog falls back to Play.
  static const String appStoreUrl = '';

  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';

  // Official sources linked inside the app.
  static const String studyGuideUrl =
      'https://www.canada.ca/en/immigration-refugees-citizenship/corporate/publications-manuals/discover-canada.html';
  static const String testInfoUrl =
      'https://www.canada.ca/en/immigration-refugees-citizenship/services/canadian-citizenship/test/study.html';
  static const String oathUrl =
      'https://www.canada.ca/en/immigration-refugees-citizenship/corporate/publications-manuals/discover-canada/read-online/oath-citizenship.html';
  static const String electionsUrl = 'https://www.elections.ca';

  // Standard RoidNet settings/contact config (skills: roidnet-standards)
  static const bool isReligiousApp = false;
  static const String feedbackCollection = 'feedback';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String whatsappNumber = '+963933025098';
  static const String contactPhone = '+963 933 025 098';
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appName : appName;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I am coming from ($appName) app and I want to inquire about custom app development services.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }
}
