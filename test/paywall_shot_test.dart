@Tags(['screenshots'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:canada_citizenship_test/core/purchases/pro_access.dart';
import 'package:canada_citizenship_test/core/purchases/purchases.dart';
import 'package:canada_citizenship_test/features/pro/paywall_page.dart';
import 'package:canada_citizenship_test/core/theme/app_theme.dart';
import 'package:canada_citizenship_test/core/store/stores.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  final f = FontLoader('Roboto')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('test/fonts/InterVariable.ttf').readAsBytesSync(),
        ),
      ),
    );
  await f.load();
  final fr = FontLoader('Fraunces')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('assets/fonts/Fraunces.ttf').readAsBytesSync(),
        ),
      ),
    );
  await fr.load();
  final i = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('test/fonts/MaterialIcons-Regular.otf').readAsBytesSync(),
        ),
      ),
    );
  await i.load();
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _save(WidgetTester t, String name) async {
  Directory('/tmp/storeshots').createSync(recursive: true);
  var ro = t.element(find.byType(RepaintBoundary).first).renderObject!;
  while (!ro.isRepaintBoundary) {
    ro = ro.parent!;
  }
  final layer = ro.debugLayer! as OffsetLayer;
  final fut = layer.toImage(ro.paintBounds, pixelRatio: 3.0);
  await t.runAsync(() async {
    final img = await fut;
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/storeshots/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
    img.dispose();
  });
}

class _G implements PurchaseGateway {
  @override
  bool get available => true;
  @override
  Future<void> init(void Function(ProStatus) onStatus) async {}
  @override
  Future<List<ProOffer>> offers({String? offeringId}) async => const [
    ProOffer(id: 'w', price: r'$4.99', kind: OfferKind.weekly),
    ProOffer(
      id: 'm',
      price: r'$9.99',
      kind: OfferKind.monthly,
      perWeek: r'$2.30',
    ),
    ProOffer(id: 'l', price: r'$29.99', kind: OfferKind.lifetime),
  ];
  @override
  Future<PurchaseOutcome> buy(String id) async => PurchaseOutcome.cancelled;
  @override
  Future<bool> restore() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);
  testWidgets('paywall', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          purchaseGatewayProvider.overrideWithValue(_G()),
        ],
        child: MaterialApp(
          theme: AppTheme.build(Brightness.light),
          home: const PaywallPage(source: PaywallSource.onboarding),
        ),
      ),
    );
    await t.pump();
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await _settle(t);
    await _save(t, 'paywall');
  });
}
