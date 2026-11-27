import 'dart:convert';
import 'dart:io';

import 'package:canada_citizenship_test/app.dart';
import 'package:canada_citizenship_test/core/store/stores.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<dynamic> load(String p) =>
    jsonDecode(File(p).readAsStringSync()) as List<dynamic>;

void main() {
  test('French content mirrors English row for row', () {
    for (final f in ['questions', 'facts', 'timeline']) {
      final en = load('assets/data/$f.json');
      final fr = load('assets/data/fr/$f.json');
      expect(fr.length, en.length, reason: f);
      for (var i = 0; i < en.length; i++) {
        expect((fr[i] as Map)['id'], (en[i] as Map)['id'], reason: '$f $i');
      }
    }
  });

  test('French questions are actually translated', () {
    final en = load('assets/data/questions.json');
    final fr = load('assets/data/fr/questions.json');
    var same = 0;
    for (var i = 0; i < en.length; i++) {
      if ((en[i] as Map)['q'] == (fr[i] as Map)['q']) same++;
    }
    expect(same, lessThan(5));
  });

  testWidgets('French onboarding shows', (tester) async {
    SharedPreferences.setMockInitialValues({'language': 'fr'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Votre route vers la citoyenneté'), findsOneWidget);
  });
}
