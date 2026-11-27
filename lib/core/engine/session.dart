import 'dart:math';

import '../data/chapters.dart';
import '../data/models.dart';
import 'leitner.dart';

/// The official test has 20 questions and needs 15 right in 45 minutes.
const examQuestions = 20;
const examPassMark = 15;
const examMinutes = 45;

/// Builds question sets for each study mode.
class SessionBuilder {
  SessionBuilder(this.content, this.stats, this.today);

  final Content content;
  final Map<String, QStat> stats;
  final int today;

  List<Question> due() => content.questions
      .where((q) => stats[q.id]?.isDue(today) ?? false)
      .toList();

  /// Questions answered wrong more recently than right (box 0 or 1).
  List<Question> weak() => content.questions.where((q) {
        final s = stats[q.id];
        return s != null && !s.isNew && s.box <= 1;
      }).toList();

  /// Mix for the daily session: due first, then new, then the rest.
  List<Question> daily(Random rnd, {int count = 10}) {
    final picked = <Question>[...due()..shuffle(rnd)];
    final fresh = content.questions
        .where((q) => stats[q.id]?.isNew ?? true)
        .toList()
      ..shuffle(rnd);
    picked.addAll(fresh);
    if (picked.length < count) {
      final rest = content.questions.where((q) => !picked.contains(q)).toList()
        ..shuffle(rnd);
      picked.addAll(rest);
    }
    return picked.take(count).toList();
  }

  List<Question> chapter(String id, Random rnd) =>
      content.inChapter(id)..shuffle(rnd);

  /// A simulated test: weighted by how much each chapter counts in the
  /// guide, drawn without repeats.
  List<Question> exam(Random rnd) {
    final pool = [...content.questions];
    final chosen = <Question>[];
    while (chosen.length < examQuestions && pool.isNotEmpty) {
      final weights = [
        for (final q in pool)
          chapterById(q.chapter).examWeight /
              content.inChapter(q.chapter).length,
      ];
      var roll = rnd.nextDouble() * weights.fold<double>(0, (a, b) => a + b);
      var i = 0;
      while (i < pool.length - 1 && roll > weights[i]) {
        roll -= weights[i];
        i++;
      }
      chosen.add(pool.removeAt(i));
    }
    return chosen;
  }
}
