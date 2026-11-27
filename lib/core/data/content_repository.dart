import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';

/// Loads the bundled study content once.
final contentProvider = FutureProvider<Content>((ref) async {
  final texts = await Future.wait([
    rootBundle.loadString('assets/data/questions.json'),
    rootBundle.loadString('assets/data/facts.json'),
    rootBundle.loadString('assets/data/timeline.json'),
    rootBundle.loadString('assets/data/provinces.json'),
  ]);
  return Content.parse(
    questions: texts[0],
    facts: texts[1],
    timeline: texts[2],
    provinces: texts[3],
  );
});
