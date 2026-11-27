import 'dart:math';

import '../data/models.dart';
import 'leitner.dart';

/// Chance that a question is answered correctly, by Leitner box.
/// Unseen questions use a cautious prior above pure guessing.
const _boxOdds = [0.40, 0.55, 0.70, 0.82, 0.90, 0.95];
const _unseenOdds = 0.35;

/// How many questions a learner needs to have answered before a readiness
/// estimate is worth showing.
const readinessMinAnswers = 20;

double questionOdds(QStat? s) =>
    (s == null || s.isNew) ? _unseenOdds : _boxOdds[s.box];

/// Average odds over the whole bank, which approximates a random test.
double averageOdds(Iterable<Question> qs, Map<String, QStat> stats) {
  if (qs.isEmpty) return 0;
  final sum = qs.fold<double>(0, (a, q) => a + questionOdds(stats[q.id]));
  return sum / qs.length;
}

/// P(score >= need out of n) when each answer is right with probability p.
double passChance(double p, {int n = 20, int need = 15}) {
  var total = 0.0;
  for (var k = need; k <= n; k++) {
    total += _choose(n, k) * pow(p, k) * pow(1 - p, n - k);
  }
  return total.clamp(0.0, 1.0);
}

double _choose(int n, int k) {
  var r = 1.0;
  for (var i = 1; i <= k; i++) {
    r = r * (n - k + i) / i;
  }
  return r;
}

/// Chapter mastery in 0..1: how far its questions have climbed the boxes.
double mastery(Iterable<Question> qs, Map<String, QStat> stats) {
  if (qs.isEmpty) return 0;
  final sum = qs.fold<double>(0, (a, q) {
    final s = stats[q.id];
    return a + ((s == null || s.isNew) ? 0 : (s.box + 1) / (maxBox + 1));
  });
  return sum / qs.length;
}
