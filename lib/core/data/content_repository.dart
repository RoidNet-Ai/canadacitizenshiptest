import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/tr.dart';
import '../store/stores.dart';
import 'models.dart';

/// Loads the bundled study content once.
final contentProvider = FutureProvider<Content>((ref) async {
  final lang = ref.watch(languageProvider);
  final dir = Lang.contentFor(lang) == 'fr' ? 'assets/data/fr' : 'assets/data';
  final texts = await Future.wait([
    rootBundle.loadString('$dir/questions.json'),
    rootBundle.loadString('$dir/facts.json'),
    rootBundle.loadString('$dir/timeline.json'),
    rootBundle.loadString('assets/data/provinces.json'),
  ]);
  return Content.parse(
    questions: texts[0],
    facts: texts[1],
    timeline: texts[2],
    provinces: texts[3],
  );
});
