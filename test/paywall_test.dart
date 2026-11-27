import 'package:canada_citizenship_test/core/purchases/pro_access.dart';
import 'package:canada_citizenship_test/core/purchases/purchases.dart';
import 'package:canada_citizenship_test/core/store/stores.dart';
import 'package:canada_citizenship_test/features/pro/paywall_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeGateway implements PurchaseGateway {
  FakeGateway(this.byOffering);
  final Map<String?, List<ProOffer>> byOffering;
  String? bought;
  @override
  bool get available => true;
  @override
  Future<void> init(void Function(ProStatus status) onStatus) async {}
  @override
  Future<List<ProOffer>> offers({String? offeringId}) async =>
      byOffering[offeringId] ?? const [];
  @override
  Future<PurchaseOutcome> buy(String offerId) async {
    bought = offerId;
    return PurchaseOutcome.pro;
  }

  @override
  Future<bool> restore() async => false;
}

const _week = ProOffer(id: 'w', price: r'$4.99', kind: OfferKind.weekly);
const _month = ProOffer(
  id: 'm',
  price: r'$9.99',
  kind: OfferKind.monthly,
  perWeek: r'$2.30',
);
const _life = ProOffer(id: 'l', price: r'$29.99', kind: OfferKind.lifetime);
const _year = ProOffer(
  id: 'y',
  price: r'$39.99',
  kind: OfferKind.annual,
  perMonth: r'$3.33',
);

Future<FakeGateway> pump(WidgetTester t, FakeGateway g, String from) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = const Size(1170, 3600);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(
        path: '/start',
        builder: (c, s) => const Scaffold(body: Text('HOME')),
      ),
      GoRoute(
        path: '/',
        builder: (c, s) => const Scaffold(body: Text('HOME')),
      ),
      GoRoute(
        path: '/pro',
        builder: (c, s) =>
            PaywallPage(source: sourceFrom(s.uri.queryParameters['from'])),
      ),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        purchaseGatewayProvider.overrideWithValue(g),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  router.push('/pro?from=$from');
  await t.pumpAndSettle();
  return g;
}

void main() {
  testWidgets(
    'shows plans with a visible close button, highlights monthly without yearly',
    (t) async {
      final g = FakeGateway({
        null: [_life, _week, _month],
      });
      await pump(t, g, 'onboarding');
      expect(find.byTooltip('Close'), findsOneWidget);
      expect(find.text('Best value'), findsOneWidget);
      expect(find.textContaining(r'$2.30/week'), findsOneWidget);
      await t.tap(find.text('Continue'));
      await t.pumpAndSettle();
      expect(g.bought, 'm');
    },
  );

  testWidgets('yearly is highlighted and shows trial and monthly equivalent', (
    t,
  ) async {
    final g = FakeGateway({
      null: [_week, _year, _life],
    });
    await pump(t, g, 'results');
    expect(find.textContaining(r'$3.33/month'), findsOneWidget);
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(g.bought, 'y');
  });

  testWidgets('closing the first paywall opens the welcome offer once', (
    t,
  ) async {
    final g = FakeGateway({
      null: [_month, _life],
      'welcome': [_month],
    });
    await pump(t, g, 'onboarding');
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.text('A one-time welcome offer'), findsOneWidget);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('without a welcome offering, close just leaves', (t) async {
    final g = FakeGateway({
      null: [_month, _life],
    });
    await pump(t, g, 'onboarding');
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });
}
