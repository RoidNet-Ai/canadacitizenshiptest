import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../config/app_config.dart';
import '../config/iap_config.dart';
import '../store/stores.dart';
import 'pro_access.dart';

enum OfferKind { weekly, monthly, annual, lifetime, other }

/// One purchasable option, already formatted by the store (price, currency).
class ProOffer {
  const ProOffer({
    required this.id,
    required this.price,
    required this.kind,
    this.perWeek,
    this.perMonth,
  });
  final String id;
  final String price;
  final OfferKind kind;

  /// Store-formatted equivalents, when the store provides them.
  final String? perWeek;
  final String? perMonth;

  bool get isLifetime => kind == OfferKind.lifetime;
}

enum PurchaseOutcome { pro, cancelled, failed }

/// Boundary around the billing SDK so UI and tests never touch it directly.
abstract class PurchaseGateway {
  bool get available;
  Future<void> init(void Function(ProStatus status) onStatus);
  Future<List<ProOffer>> offers({String? offeringId});
  Future<PurchaseOutcome> buy(String offerId);
  Future<bool> restore();
}

class NoopGateway implements PurchaseGateway {
  @override
  bool get available => false;
  @override
  Future<void> init(void Function(ProStatus status) onStatus) async {}
  @override
  Future<List<ProOffer>> offers({String? offeringId}) async => const [];
  @override
  Future<PurchaseOutcome> buy(String offerId) async => PurchaseOutcome.failed;
  @override
  Future<bool> restore() async => false;
}

class RevenueCatGateway implements PurchaseGateway {
  final Map<String, Package> _packages = {};
  bool _configured = false;

  static String get _key =>
      Platform.isIOS ? IAPConfig.keyIos : IAPConfig.keyAndroid;

  @override
  bool get available => _configured;

  void Function(ProStatus)? _onStatus;

  /// Pro comes from purchase dates, not from the entitlement alone: the store
  /// never expires a non-renewing pass. The entitlement only has to exist.
  ProStatus _status(CustomerInfo i) {
    if (!i.entitlements.active.containsKey(IAPConfig.entitlementId)) {
      return ProStatus.none;
    }
    final txns = <PassPurchase>[];
    for (final t in i.nonSubscriptionTransactions) {
      final d = DateTime.tryParse(t.purchaseDate);
      if (d != null) txns.add(PassPurchase(t.productIdentifier, d));
    }
    // A one-time product may also be reported as the entitlement's own product.
    final ent = i.entitlements.active[IAPConfig.entitlementId]!;
    if (IAPConfig.lifetimeIds.contains(ent.productIdentifier)) {
      txns.add(PassPurchase(ent.productIdentifier, DateTime.now()));
    }
    return ProStatus.evaluate(txns);
  }

  ProStatus _emit(CustomerInfo i) {
    final s = _status(i);
    _onStatus?.call(s);
    return s;
  }

  @override
  Future<void> init(void Function(ProStatus status) onStatus) async {
    if (_key.isEmpty) return;
    _onStatus = onStatus;
    try {
      await Purchases.configure(PurchasesConfiguration(_key));
      _configured = true;
      Purchases.addCustomerInfoUpdateListener(_emit);
      _emit(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('Purchases init failed: $e');
    }
  }

  /// The catalog uses custom package ids (pass_1week, pass_1month) and the
  /// $rc_lifetime package, so the kind comes from the product id first.
  static OfferKind _kind(Package p) {
    final id = p.storeProduct.identifier;
    if (id.contains('pass_1week')) return OfferKind.weekly;
    if (id.contains('pass_1month')) return OfferKind.monthly;
    if (id.contains('pro_lifetime')) return OfferKind.lifetime;
    return switch (p.packageType) {
      PackageType.weekly => OfferKind.weekly,
      PackageType.monthly => OfferKind.monthly,
      PackageType.annual => OfferKind.annual,
      PackageType.lifetime => OfferKind.lifetime,
      _ => OfferKind.other,
    };
  }

  /// [offeringId] null means the current offering; "welcome" is the one-time
  /// discount offering, which may not exist (then the list is empty).
  @override
  Future<List<ProOffer>> offers({String? offeringId}) async {
    if (!_configured) return const [];
    try {
      final all = await Purchases.getOfferings();
      final o = offeringId == null ? all.current : all.getOffering(offeringId);
      final pkgs = o?.availablePackages ?? const <Package>[];
      for (final p in pkgs) {
        _packages['${offeringId ?? ''}/${p.identifier}'] = p;
      }
      final list = [
        for (final p in pkgs)
          ProOffer(
            id: '${offeringId ?? ''}/${p.identifier}',
            price: p.storeProduct.priceString,
            kind: _kind(p),
            perWeek: p.storeProduct.pricePerWeekString,
            perMonth: p.storeProduct.pricePerMonthString,
          ),
      ];
      list.sort((a, b) => a.kind.index.compareTo(b.kind.index));
      return list;
    } catch (e) {
      debugPrint('Offerings failed: $e');
      return const [];
    }
  }

  @override
  Future<PurchaseOutcome> buy(String offerId) async {
    final p = _packages[offerId];
    if (p == null) return PurchaseOutcome.failed;
    try {
      final r = await Purchases.purchase(PurchaseParams.package(p));
      return _emit(r.customerInfo).activeAt(DateTime.now())
          ? PurchaseOutcome.pro
          : PurchaseOutcome.failed;
    } catch (e) {
      final code = e is Exception
          ? PurchasesErrorHelper.getErrorCode(e as dynamic)
          : null;
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseOutcome.cancelled;
      }
      debugPrint('Purchase failed: $e');
      return PurchaseOutcome.failed;
    }
  }

  @override
  Future<bool> restore() async {
    if (!_configured) return false;
    try {
      return _emit(await Purchases.restorePurchases()).activeAt(DateTime.now());
    } catch (e) {
      debugPrint('Restore failed: $e');
      return false;
    }
  }
}

final purchaseGatewayProvider = Provider<PurchaseGateway>(
  (ref) => AppConfig.iapEnabled ? RevenueCatGateway() : NoopGateway(),
);

/// Whether Pro is active right now. The last known status is cached so ads never
/// flash for a paying user on a cold start; the billing SDK corrects it right
/// after launch. A pass turns itself off at its end date.
class ProNotifier extends Notifier<bool> with WidgetsBindingObserver {
  ProStatus _status = ProStatus.none;
  Timer? _timer;

  @override
  bool build() {
    final p = ref.read(prefsProvider);
    final ms = p.getInt(IAPConfig.proUntilKey);
    _status = ProStatus(
      lifetime: p.getBool(IAPConfig.proLifetimeKey) ?? false,
      until: ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms),
    );
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      _timer?.cancel();
      WidgetsBinding.instance.removeObserver(this);
    });
    _arm();
    return _status.activeAt(DateTime.now());
  }

  void apply(ProStatus s) {
    _status = s;
    final p = ref.read(prefsProvider);
    p.setBool(IAPConfig.proLifetimeKey, s.lifetime);
    if (s.until == null) {
      p.remove(IAPConfig.proUntilKey);
    } else {
      p.setInt(IAPConfig.proUntilKey, s.until!.millisecondsSinceEpoch);
    }
    _arm();
    _refresh();
  }

  void _refresh() {
    final now = _status.activeAt(DateTime.now());
    if (now != state) state = now;
  }

  void _arm() {
    _timer?.cancel();
    final end = _status.expires;
    if (end == null) return;
    final wait = end.difference(DateTime.now());
    if (wait.isNegative) return;
    // Timers over a day are re-armed on resume; keep the delay in range.
    _timer = Timer(
      wait > const Duration(days: 20) ? const Duration(days: 20) : wait,
      () {
        _refresh();
        _arm();
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
      _arm();
    }
  }

  Future<void> start() => ref.read(purchaseGatewayProvider).init(apply);
}

final proProvider = NotifierProvider<ProNotifier, bool>(ProNotifier.new);

final offersProvider = FutureProvider.autoDispose
    .family<List<ProOffer>, String?>(
      (ref, offeringId) =>
          ref.read(purchaseGatewayProvider).offers(offeringId: offeringId),
    );

/// Monetization UI (paywalls, gates) exists only when a build turns IAP on.
bool get monetizationOn => AppConfig.iapEnabled;

/// Pro-only feature check. Returns true when the feature may run. Otherwise it
/// opens the paywall (only when a build has purchases on) and returns false.
bool proAllowed(BuildContext context, WidgetRef ref) {
  if (!monetizationOn || ref.read(proProvider)) return true;
  context.push('/pro?from=feature');
  return false;
}
