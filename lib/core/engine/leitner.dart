/// Spaced repetition with five boxes. A right answer moves a question up one
/// box and schedules it further out; a wrong answer sends it back to box 0.
const leitnerDays = [0, 1, 3, 7, 14, 30];
const maxBox = 5;

/// What the app remembers about one question.
class QStat {
  const QStat({
    this.box = 0,
    this.seen = 0,
    this.right = 0,
    this.dueDay = 0,
  });

  factory QStat.fromList(List<dynamic> l) => QStat(
        box: l[0] as int,
        seen: l[1] as int,
        right: l[2] as int,
        dueDay: l[3] as int,
      );

  final int box;
  final int seen;
  final int right;

  /// Day number (days since the epoch) when the question is due again.
  final int dueDay;

  bool get isNew => seen == 0;
  bool isDue(int today) => !isNew && dueDay <= today;

  QStat answered({required bool correct, required int today}) {
    final next = correct ? (box + 1).clamp(0, maxBox) : 0;
    return QStat(
      box: next,
      seen: seen + 1,
      right: right + (correct ? 1 : 0),
      dueDay: today + leitnerDays[next],
    );
  }

  List<int> toList() => [box, seen, right, dueDay];
}

/// Days since the epoch in local calendar terms.
int dayNumber(DateTime t) =>
    DateTime.utc(t.year, t.month, t.day).millisecondsSinceEpoch ~/ 86400000;
