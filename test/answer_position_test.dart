import 'dart:io';
import 'dart:math';

import 'package:canada_citizenship_test/core/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answer-position audit. MC options are shuffled at presentation time
/// (Fisher-Yates via List.shuffle), so the spread should be uniform; these
/// tests lock that behaviour and guard against authored imbalance.
void main() {
  final content = Content.parse(
    questions: File('assets/data/questions.json').readAsStringSync(),
    facts: File('assets/data/facts.json').readAsStringSync(),
    timeline: File('assets/data/timeline.json').readAsStringSync(),
    provinces: File('assets/data/provinces.json').readAsStringSync(),
  );

  test('presented correct-answer positions are evenly spread', () {
    final mc = content.questions.where((q) => !q.isTrueFalse).toList();
    final counts = [0, 0, 0, 0];
    final rnd = Random(20261129);
    const trials = 200;
    for (final q in mc) {
      final per = [0, 0, 0, 0];
      for (var t = 0; t < trials; t++) {
        final p = Presented.of(q, rnd);
        expect(p.options[p.correctIndex], q.correct, reason: q.id);
        expect(p.options.toSet().length, p.options.length, reason: q.id);
        expect(p.options.length, 4, reason: q.id);
        counts[p.correctIndex]++;
        per[p.correctIndex]++;
      }
      // Deterministic seed: each slot 50 +/- 30 over 200 trials (>4 sigma).
      for (final n in per) {
        expect((n - trials / 4).abs(), lessThan(30), reason: q.id);
      }
    }
    final total = mc.length * trials;
    for (final n in counts) {
      expect(n / total, closeTo(0.25, 0.02));
    }
  });

  test('true/false answers stay balanced', () {
    final tf = content.questions.where((q) => q.isTrueFalse).toList();
    expect(tf.length, greaterThan(20));
    final t = tf.where((q) => q.correct == 'True').length;
    expect((t - tf.length / 2).abs() / tf.length, lessThan(0.15));
  });
}
