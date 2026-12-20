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
  if (ar == null) {
    // A missing font costs one frame, not the suite. setUpAll throwing here
    // meant every run of this harness died before the first frame, which is
    // why this repo's store set has never been produced by CI.
    // ignore: avoid_print
    print('state views: no NotoSansArabic on this machine, so the Arabic '
        'frames are skipped rather than drawn in a fallback that would not '
        'prove glyph coverage');
    return;
  }
  final loader = FontLoader('NotoSansArabic')
    ..addFont(Future.value(ByteData.sublistView(ar.readAsBytesSync())));
  await loader.load();
  AppTheme.fallback = const ['NotoSansArabic'];
  _arabicLoaded = true;
}

/// The Arabic font, from the repo first and the system second. Never from an
/// absolute path in one machine's /tmp: that is a test which can only pass
/// where it was first run.
File? _arabicFont() {
  for (final path in const [
    'test/fonts/noto/NotoSansArabic-Regular.ttf',
    'test/fonts/noto/NotoSansArabic.ttf',
    '/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf',
  ]) {
    final f = File(path);
    if (f.existsSync()) return f;
  }
  return null;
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
      // ignore: avoid_print
      print('state views: skipped, this machine has no Arabic font to draw with');
      return;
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
