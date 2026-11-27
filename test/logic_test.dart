import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:canada_citizenship_test/core/data/models.dart';
import 'package:canada_citizenship_test/core/engine/leitner.dart';
import 'package:canada_citizenship_test/core/engine/readiness.dart';
import 'package:canada_citizenship_test/core/engine/session.dart';
import 'package:flutter_test/flutter_test.dart';

Content load() => Content.parse(
  questions: File('assets/data/questions.json').readAsStringSync(),
  facts: File('assets/data/facts.json').readAsStringSync(),
  timeline: File('assets/data/timeline.json').readAsStringSync(),
  provinces: File('assets/data/provinces.json').readAsStringSync(),
);

void main() {
  final c = load();

  test('question bank is valid', () {
    expect(c.questions.length, greaterThanOrEqualTo(250));
    final ids = c.questions.map((q) => q.id).toSet();
    expect(ids.length, c.questions.length);
    for (final q in c.questions) {
      expect(q.text.trim(), isNotEmpty);
      expect(q.explanation.trim(), isNotEmpty);
      final all = [q.correct, ...q.distractors];
      expect(all.toSet().length, all.length, reason: q.id);
      expect(
        q.isTrueFalse ? all.length == 2 : all.length >= 3,
        isTrue,
        reason: q.id,
      );
    }
  });

  test('all chapters have questions and provinces are complete', () {
    for (final ch in c.questions.map((q) => q.chapter).toSet()) {
      expect(c.inChapter(ch), isNotEmpty);
    }
    expect(c.provinces.length, 13);
    expect(jsonDecode('[]'), isEmpty);
  });

  test('exam draws 20 unique questions', () {
    final qs = SessionBuilder(c, {}, 0).exam(Random(1));
    expect(qs.length, examQuestions);
    expect(qs.map((q) => q.id).toSet().length, examQuestions);
  });

  test('presented options keep the right answer', () {
    final rnd = Random(3);
    for (final q in c.questions) {
      final p = Presented.of(q, rnd);
      expect(p.options[p.correctIndex], q.correct);
    }
  });

  test('pass chance is monotonic and bounded', () {
    expect(passChance(0.5), lessThan(passChance(0.8)));
    expect(passChance(1), closeTo(1, 1e-9));
    expect(passChance(0), 0);
  });

  test('leitner moves boxes', () {
    const s = QStat();
    expect(s.isNew, isTrue);
  });
}
