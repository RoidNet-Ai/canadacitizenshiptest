import 'package:canada_citizenship_test/core/config/iap_config.dart';
import 'package:canada_citizenship_test/core/purchases/pro_access.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime(2027, 1, 10, 12);
  test('no purchase means no Pro', () {
    expect(ProStatus.evaluate(const []).activeAt(t0), isFalse);
  });
  test('week pass lasts 7 days from purchase date', () {
    final s = ProStatus.evaluate([PassPurchase(IAPConfig.weekId, t0)]);
    expect(s.activeAt(t0.add(const Duration(days: 6, hours: 23))), isTrue);
    expect(s.activeAt(t0.add(const Duration(days: 7, minutes: 1))), isFalse);
  });
  test('month pass lasts 30 days', () {
    final s = ProStatus.evaluate([PassPurchase(IAPConfig.monthId, t0)]);
    expect(s.activeAt(t0.add(const Duration(days: 29))), isTrue);
    expect(s.activeAt(t0.add(const Duration(days: 31))), isFalse);
  });
  test('latest pass wins, passes do not stack', () {
    final s = ProStatus.evaluate([
      PassPurchase(IAPConfig.weekId, t0),
      PassPurchase(IAPConfig.monthId, t0.add(const Duration(days: 2))),
    ]);
    expect(s.until, t0.add(const Duration(days: 32)));
  });
  test('lifetime never expires', () {
    final s = ProStatus.evaluate([PassPurchase(IAPConfig.lifetimeId, t0)]);
    expect(s.activeAt(t0.add(const Duration(days: 4000))), isTrue);
    expect(s.expires, isNull);
  });
  test('welcome lifetime is permanent too', () {
    final s = ProStatus.evaluate([
      PassPurchase(IAPConfig.lifetimeWelcomeId, t0),
    ]);
    expect(s.activeAt(t0.add(const Duration(days: 4000))), isTrue);
  });
  test('unknown products grant nothing', () {
    expect(
      ProStatus.evaluate([PassPurchase('other', t0)]).activeAt(t0),
      isFalse,
    );
  });
}
