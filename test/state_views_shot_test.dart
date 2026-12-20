@Tags(['screenshots'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:canada_citizenship_test/core/theme/app_theme.dart';
import 'package:canada_citizenship_test/widgets/common.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _fonts() async {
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
  final ar = _arabicFont();
  final loader = FontLoader('NotoSansArabic')
    ..addFont(Future.value(ByteData.sublistView(ar.readAsBytesSync())));
  await loader.load();
  AppTheme.fallback = const ['NotoSansArabic'];
  _arabicLoaded = true;
}

/// The Arabic font, from the package. Never from a system path: a font that
/// exists on the machine that wrote the harness and not on the runner turns the
/// Arabic frames into a silent omission, and the store set then looks complete
/// while the half that proves RTL and glyph coverage was never drawn.
File _arabicFont() {
  final f = File('test/fonts/NotoSansArabic-Regular.ttf');
  if (!f.existsSync()) {
    fail(
      'Screenshot harness font missing: ${f.path}. The Arabic font is bundled '
      'in test/fonts/ so a run does not depend on the machine; commit the file '
      'or restore it from git history.',
    );
  }
  return f;
}

var _arabicLoaded = false;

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fonts);

  testWidgets('state views', (t) async {
    if (!_arabicLoaded) {
      fail('state views: frames drawn before the Arabic font loaded');
    }
    t.view.physicalSize = const Size(1170, 1200);
    t.view.devicePixelRatio = 3.0;
    addTearDown(t.view.reset);
    Future<void> shot(Widget w, String name, {bool rtl = false}) async {
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390, 400)),
          child: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: MaterialApp(
              theme: AppTheme.build(Brightness.light),
              home: Scaffold(body: w),
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 200));
      await _save(t, name);
    }

    await shot(
      StateView(
        icon: Icons.fact_check_outlined,
        title: 'No simulated tests yet.',
        actionLabel: 'Test day',
        onAction: () {},
      ),
      'state_empty_en',
    );
    await shot(
      StateView(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load content.',
        actionLabel: 'Try again',
        onAction: () {},
      ),
      'state_error_en',
    );
    await shot(
      StateView(
        icon: Icons.cloud_off_rounded,
        title: 'تعذر تحميل المحتوى.',
        actionLabel: 'حاول مجددًا',
        onAction: () {},
      ),
      'state_error_ar',
      rtl: true,
    );
  });
}
