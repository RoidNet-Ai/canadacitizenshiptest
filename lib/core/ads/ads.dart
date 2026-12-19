import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../config/app_config.dart';
import '../purchases/purchases.dart';

/// Ads sit behind three gates: the build flag, the pro entitlement and user
/// consent (UMP). Nothing from the ads SDK runs until consent allows it.
class AdService {
  AdService._();

  static bool _started = false;
  static bool ready = false;
  static final ValueNotifier<bool> readyNotifier = ValueNotifier(false);
  static InterstitialAd? _interstitial;
  static int _rounds = 0;
  static DateTime? _lastShown;

  static String get bannerId =>
      Platform.isIOS ? AdConfig.bannerIos : AdConfig.bannerAndroid;
  static String get interstitialId =>
      Platform.isIOS ? AdConfig.interstitialIos : AdConfig.interstitialAndroid;

  /// Consent first, then SDK init. Safe to call more than once.
  static Future<void> start({required bool pro}) async {
    if (!AppConfig.adsEnabled || pro || _started || bannerId.isEmpty) return;
    _started = true;
    try {
      final done = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          await ConsentForm.loadAndShowConsentFormIfRequired(
            (_) => (done.isCompleted ? null : done.complete()),
          );
        },
        (_) => (done.isCompleted ? null : done.complete()),
      );
      await done.future;
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.g),
      );
      await MobileAds.instance.initialize();
      ready = true;
      readyNotifier.value = true;
      _loadInterstitial();
    } catch (e) {
      debugPrint('Ads start failed: $e');
    }
  }

  static void stop() {
    ready = false;
    readyNotifier.value = false;
    _interstitial?.dispose();
    _interstitial = null;
  }

  static void _loadInterstitial() {
    if (!ready || interstitialId.isEmpty || _interstitial != null) return;
    InterstitialAd.load(
      adUnitId: interstitialId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (e) =>
            debugPrint('Interstitial load failed: ${e.message}'),
      ),
    );
  }

  /// Call when a practice round ends. Spaced out, and never for mock tests.
  static void roundFinished({required bool pro}) {
    if (!ready || pro) return;
    _rounds++;
    if (_rounds < 2 || (_rounds - 1) % AdConfig.interstitialEveryNRounds != 0) {
      return;
    }
    final last = _lastShown;
    if (last != null &&
        DateTime.now().difference(last) < AdConfig.interstitialMinGap) {
      return;
    }
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    _lastShown = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        _loadInterstitial();
      },
    );
    ad.show();
  }

  static Future<bool> privacyOptionsRequired() async {
    if (!AppConfig.adsEnabled) return false;
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  static Future<void> showPrivacyOptions() =>
      ConsentForm.showPrivacyOptionsForm((_) {});
}

/// Adaptive-free standard banner. Renders nothing unless ads are ready.
class AdBanner extends ConsumerStatefulWidget {
  const AdBanner({super.key});
  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner> {
  BannerAd? _ad;

  @override
  void initState() {
    super.initState();
    AdService.readyNotifier.addListener(_maybeLoad);
    _maybeLoad();
  }

  void _maybeLoad() {
    if (_ad != null || !AdService.ready || ref.read(proProvider)) return;
    _ad = BannerAd(
      adUnitId: AdService.bannerId,
      size: AdSize.banner,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (_) => mounted ? setState(() {}) : null,
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    AdService.readyNotifier.removeListener(_maybeLoad);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pro = ref.watch(proProvider);
    final ad = _ad;
    if (pro || ad == null || !AdService.ready) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
