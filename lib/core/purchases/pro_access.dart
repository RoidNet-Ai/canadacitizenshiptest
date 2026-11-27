import '../config/iap_config.dart';

/// One one-time store purchase (pass or lifetime) as the billing SDK reports it.
class PassPurchase {
  const PassPurchase(this.productId, this.purchased);
  final String productId;
  final DateTime purchased;
}

/// What the user is allowed to use, worked out from purchase dates.
///
/// Passes are non-renewing, so the store never expires them and the billing SDK
/// keeps the entitlement active. The app therefore grants Pro until the purchase
/// date plus the pass length, and treats the lifetime product as permanent.
class ProStatus {
  const ProStatus({this.lifetime = false, this.until});

  final bool lifetime;
  final DateTime? until;

  static const none = ProStatus();

  bool activeAt(DateTime now) =>
      lifetime || (until != null && now.isBefore(until!));

  /// Latest moment this status can still change by itself (null when it cannot).
  DateTime? get expires => lifetime ? null : until;

  static ProStatus evaluate(Iterable<PassPurchase> purchases) {
    var lifetime = false;
    DateTime? until;
    for (final p in purchases) {
      if (IAPConfig.lifetimeIds.contains(p.productId)) {
        lifetime = true;
        continue;
      }
      final days = IAPConfig.passDays[p.productId];
      if (days == null) continue;
      final end = p.purchased.add(Duration(days: days));
      if (until == null || end.isAfter(until)) until = end;
    }
    return ProStatus(lifetime: lifetime, until: until);
  }
}
