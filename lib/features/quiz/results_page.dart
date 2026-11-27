import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/chapters.dart';
import '../../core/data/models.dart';
import '../../core/engine/session.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/rings.dart';
import '../../core/i18n/tr.dart';

/// What a finished session hands to the results screen.
class SessionOutcome {
  const SessionOutcome({
    required this.title,
    required this.items,
    required this.answers,
    this.seconds,
    this.isExam = false,
  });

  final String title;
  final List<Presented> items;

  /// Chosen option index per item, null when unanswered.
  final List<int?> answers;
  final int? seconds;
  final bool isExam;

  bool isRight(int i) => answers[i] == items[i].correctIndex;
  int get score => List.generate(items.length, isRight).where((r) => r).length;
}

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key, required this.outcome});

  final SessionOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final o = outcome;
    final total = o.items.length;
    final passed = o.isExam && o.score >= examPassMark;
    final scheme = Theme.of(context).colorScheme;
    final wrong = [
      for (var i = 0; i < total; i++)
        if (!o.isRight(i)) i,
    ];
    final byChapter = <String, List<int>>{};
    for (var i = 0; i < total; i++) {
      final c = byChapter.putIfAbsent(
        o.items[i].question.chapter,
        () => [0, 0],
      );
      c[1]++;
      if (o.isRight(i)) c[0]++;
    }
    final headline = !o.isExam
        ? (o.score == total ? tr('Perfect round') : tr('Round complete'))
        : passed
        ? tr('You passed')
        : tr('Not yet');
    final subline = !o.isExam
        ? tr('Every miss goes to your memory box so you see it again soon.')
        : passed
        ? tr('You scored {n} or more. The real test allows three attempts.', {
            'n': examPassMark,
          })
        : tr('You need {n} of {t}. Review the misses below and try again.', {
            'n': examPassMark,
            't': examQuestions,
          });
    return Scaffold(
      appBar: AppBar(
        title: Text(o.title),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go('/'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  ProgressRing(
                    value: total == 0 ? 0 : o.score / total,
                    size: 110,
                    stroke: 11,
                    color: o.isExam && !passed
                        ? AppColors.maple_(context)
                        : AppColors.success(context),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${o.score}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(
                          tr('of {n}', {'n': total}),
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headline,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subline,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                        ),
                        if (o.seconds != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            tr('Time {t}', {'t': formatDuration(o.seconds!)}),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(tr('By chapter')),
          for (final e in byChapter.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      chapterById(e.key).title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: e.value[0] / e.value[1],
                        minHeight: 10,
                        color: AppColors.success(context),
                        backgroundColor: scheme.outlineVariant,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      '${e.value[0]}/${e.value[1]}',
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          if (wrong.isNotEmpty) ...[
            SectionTitle(tr('Review {n} to learn', {'n': wrong.length})),
            for (final i in wrong)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            o.items[i].question.text,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          if (o.answers[i] != null)
                            Text(
                              tr('You chose: {a}', {
                                'a': o.items[i].options[o.answers[i]!],
                              }),
                              style: TextStyle(
                                color: AppColors.maple_(context),
                              ),
                            ),
                          Text(
                            tr('Correct: {a}', {
                              'a': o.items[i].question.correct,
                            }),
                            style: TextStyle(
                              color: AppColors.success(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(o.items[i].question.explanation),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.go('/'),
            child: Text(tr('Back to home')),
          ),
        ],
      ),
    );
  }
}
