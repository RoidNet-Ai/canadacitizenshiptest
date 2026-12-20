@Tags(['screenshots'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:canada_citizenship_test/app.dart';
import 'package:canada_citizenship_test/core/data/chapters.dart';
import 'package:canada_citizenship_test/core/data/models.dart';
import 'package:canada_citizenship_test/core/engine/leitner.dart';
import 'package:canada_citizenship_test/core/i18n/tr.dart';
import 'package:canada_citizenship_test/core/store/stores.dart';
import 'package:canada_citizenship_test/features/quiz/quiz_page.dart';
import 'package:canada_citizenship_test/features/quiz/results_page.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:canada_citizenship_test/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 11, 26, 9);

/// Language of the capture: --dart-define=SHOT_LANG=fr writes /tmp/storeshots_fr.
const _lang = String.fromEnvironment('SHOT_LANG', defaultValue: 'en');
final _dir = _lang == 'en' ? '/tmp/storeshots' : '/tmp/storeshots_$_lang';

/// Frames this run wrote. Printed at the end, so a run that drew one
/// language or stopped halfway cannot read as a complete set.
var _frames = 0;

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
  // Non-Latin captures: the Noto fonts are committed beside the other test
  // fonts, so a clean checkout can regenerate every locale it ships.
  const noto = ['NotoSansSC', 'NotoSansDevanagari', 'NotoSansGurmukhi', 'NotoSansArabic', 'NotoNastaliqUrdu'];
  final used = <String>[];
  for (final n in noto) {
    final file = File('test/fonts/noto/$n.ttf');
    if (!file.existsSync()) continue;
    final l = FontLoader(n)
      ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    await l.load();
    used.add(n);
  }
  AppTheme.fallback = used;
}

String get _data => _lang == 'fr' ? 'assets/data/fr' : 'assets/data';

Content _content() => Content.parse(
  questions: File('$_data/questions.json').readAsStringSync(),
  facts: File('$_data/facts.json').readAsStringSync(),
  timeline: File('$_data/timeline.json').readAsStringSync(),
  provinces: File('assets/data/provinces.json').readAsStringSync(),
);

Map<String, Object> _seed(Content c) {
  final today = dayNumber(_now);
  final stats = <String, List<int>>{};
  for (var i = 0; i < c.questions.length; i++) {
    if (i % 5 == 4) continue;
    final box = 2 + i % 4;
    stats[c.questions[i].id] = [box, 3, 2 + (i % 2), today + (i % 4) - 1];
  }
  final days = <String, int>{
    for (var d = 1; d <= 6; d++) '${today - d}': 12 + d,
    '$today': 14,
  };
  return {
    'onboarded': true,
    'theme': 'light',
    'daily_goal': 20,
    'test_date': DateTime(2027, 1, 15).toIso8601String(),
    'stats': jsonEncode(stats),
    'answers_by_day': jsonEncode(days),
    'exams': [
      jsonEncode(
        ExamResult(
          at: _now.subtract(const Duration(days: 2)),
          score: 16,
          total: 20,
          seconds: 1260,
          wrongIds: const [],
        ).toJson(),
      ),
    ],
  };
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _save(WidgetTester t, String name) async {
  Directory(_dir).createSync(recursive: true);
  var ro = t.element(find.byType(RepaintBoundary).first).renderObject!;
  while (!ro.isRepaintBoundary) {
    ro = ro.parent!;
  }
  final layer = ro.debugLayer! as OffsetLayer;
  final fut = layer.toImage(ro.paintBounds, pixelRatio: 3.0);
  await t.runAsync(() async {
    final img = await fut;
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$_dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    img.dispose();
  });
  _frames++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  for (final dark in [false]) {
    testWidgets('store screenshots ${dark ? 'dark' : 'light'}', (t) async {
      final c = _content();
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3.0;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues(
        _seed(c)
          ..['theme'] = dark ? 'dark' : 'light'
          ..['language'] = _lang,
      );
      final prefs = await SharedPreferences.getInstance();
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            clockProvider.overrideWithValue(() => _now),
          ],
          child: const App(),
        ),
      );
      await t.pump();
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      for (
        var k = 0;
        k < 4 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
        k++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 500)),
        );
        await _settle(t);
      }
      final sfx = dark ? '_dark' : '';
      GoRouter r() =>
          GoRouter.of(t.element(find.byType(RepaintBoundary).first));

      await _save(t, 'home$sfx');
      r().go('/path');
      await _settle(t);
      await _save(t, 'path$sfx');
      r().go('/progress');
      await _settle(t);
      await _save(t, 'stats$sfx');
      r().go('/explore');
      await _settle(t);
      await _save(t, 'explore$sfx');
      if (dark) return;

      // The quiz header is the chapter's own title in the app language. A
      // hardcoded English/French pair printed English in the other six
      // interface languages this app publishes. The guide's longest chapter
      // titles truncate in the bar, so the frame uses the chapter whose own
      // title fits, with that chapter's questions.
      Lang.code = _lang;
      final shotChapter = chapters.reduce((a, b) => b.title.length < a.title.length ? b : a);
      final qs = c.inChapter(shotChapter.id).take(5).toList();
      r().push(
        '/quiz',
        extra: QuizConfig(title: shotChapter.title, questions: qs),
      );
      await _settle(t);
      final opts = find.byType(InkWell);
      // Tap the first option tile after the close button.
      await t.tap(find.text(qs.first.correct));
      await _settle(t);
      await _save(t, 'quiz');
      r().pop();
      await _settle(t);

      final rnd = Random(7);
      final items = [
        for (final q in c.questions.take(20)) Presented.of(q, rnd),
      ];
      final answers = [
        for (var i = 0; i < 20; i++)
          i % 5 == 0
              ? (items[i].correctIndex + 1) % items[i].options.length
              : items[i].correctIndex,
      ];
      r().push(
        '/results',
        extra: SessionOutcome(
          title: tr('Test day'),
          items: items,
          answers: answers,
          seconds: 1260,
          isExam: true,
        ),
      );
      await _settle(t);
      await _save(t, 'results');
      r().go('/');
      await _settle(t);

      r().push('/maplab');
      await _settle(t);
      final title = t
          .widgetList<Text>(
            find.textContaining(tr('Tap {name}').split('{').first),
          )
          .first
          .data!;
      final target = c.provinces.firstWhere(
        (p) => title == tr('Tap {name}', {'name': provinceName(p)}),
      );
      await t.tap(find.text(target.code));
      await _settle(t);
      await _save(t, 'maplab');
      r().pop();
      await _settle(t);
      r().push('/oath');
      await _settle(t);
      await t.tap(find.byType(Slider));
      await _settle(t);
      await _save(t, 'oath');
      r().pop();
      await _settle(t);
      r().push('/timeline');
      await _settle(t);
      await _save(t, 'timeline');
      r().pop();
      await _settle(t);
      r().push('/cards');
      await _settle(t);
      await t.tap(find.text(tr('Tap to flip')));
      await _settle(t);
      await _save(t, 'cards');
      expect(opts, findsWidgets);

      // Dark theme: switch live, then capture the same screens again.
      ProviderScope.containerOf(t.element(find.byType(RepaintBoundary).first))
          .read(settingsProvider.notifier)
          .setTheme('dark');
      r().go('/');
      await _settle(t);
      await _save(t, 'home_dark');
      r().go('/path');
      await _settle(t);
      await _save(t, 'path_dark');

      print('store shots: lang=$_lang frames=$_frames dir=$_dir');
      // Twelve frames a language: the ten the store frames are cut from plus
      // the two dark-theme screens. A run that writes fewer has stopped early
      // and must not read as a complete set.
      expect(_frames, 12,
          reason: 'the capture wrote $_frames frames for lang=$_lang, not 12: '
              'a short run must not read as a complete set');
    });
  }
}
