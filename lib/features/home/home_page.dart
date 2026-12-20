import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/content_repository.dart';
import '../../core/engine/leitner.dart';
import '../../core/engine/readiness.dart';
import '../../core/engine/session.dart';
import '../../core/store/stores.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/leaf_mark.dart';
import '../../widgets/rings.dart';
import '../quiz/quiz_page.dart';
import '../../core/purchases/purchases.dart';
import '../../core/i18n/tr.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider);
    final settings = ref.watch(settingsProvider);
    final progress = ref.watch(progressProvider);
    final now = ref.watch(clockProvider)();
    final today = dayNumber(now);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            LeafMark(size: 22, color: AppColors.maple_(context)),
            const SizedBox(width: 8),
            Text(tr('Citizen Prep')),
          ],
        ),
        actions: [
          IconButton(
            tooltip: tr('Settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StateView(
          icon: Icons.cloud_off_rounded,
          title: tr('Could not load content.'),
          actionLabel: tr('Try again'),
          onAction: () => ref.invalidate(contentProvider),
        ),
        data: (c) {
          final builder = SessionBuilder(c, progress.stats, today);
          final dueCount = builder.due().length;
          final done = progress.answeredOn(today);
          final goal = settings.dailyGoal;
          final answered = progress.totalAnswered;
          final ready = answered >= readinessMinAnswers;
          final chance = passChance(averageOdds(c.questions, progress.stats));
          final daysLeft = settings.testDate
              ?.difference(DateTime(now.year, now.month, now.day))
              .inDays;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      ProgressRing(
                        value: goal == 0 ? 0 : done / goal,
                        size: 96,
                        stroke: 10,
                        color: AppColors.gold(context),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('$done', style: text.headlineSmall),
                            Text(
                              tr('of {n}', {'n': goal}),
                              style: text.labelMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              done >= goal
                                  ? tr('Goal reached')
                                  : tr('Today\'s goal'),
                              style: text.titleLarge,
                            ),
                            if (progress.streak(today) > 0) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 18,
                                    color: AppColors.gold(context),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    tr('{n} day streak', {
                                      'n': progress.streak(today),
                                    }),
                                    style: text.labelLarge,
                                  ),
                                ],
                              ),
                            ],
                            if (daysLeft != null && daysLeft >= 0) ...[
                              const SizedBox(height: 4),
                              Text(
                                daysLeft == 0
                                    ? tr('Test day is today')
                                    : tr('{n} days to your test', {
                                        'n': daysLeft,
                                      }),
                                style: text.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  dueCount > 0
                      ? tr('Start today\'s session ({n} to review)', {
                          'n': dueCount,
                        })
                      : tr('Start today\'s session'),
                ),
                onPressed: () => context.push(
                  '/quiz',
                  extra: QuizConfig(
                    title: tr('Today'),
                    questions: builder.daily(Random(), count: 10),
                  ),
                ),
              ),
              SectionTitle(tr('Readiness')),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ready
                      ? Column(
                          children: [
                            Gauge(
                              value: chance,
                              width: 220,
                              color: chance >= 0.8
                                  ? AppColors.success(context)
                                  : AppColors.gold(context),
                              track: scheme.outlineVariant,
                              child: Text(
                                '${(chance * 100).round()}%',
                                style: text.headlineMedium,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              tr(
                                'Estimated chance of passing a 20 question test today.',
                              ),
                              textAlign: TextAlign.center,
                              style: text.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        )
                      : Text(
                          tr(
                            'Answer {n} more questions to unlock your readiness estimate.',
                            {'n': readinessMinAnswers - answered},
                          ),
                          style: text.bodyLarge,
                        ),
                ),
              ),
              SectionTitle(tr('Study')),
              ActionTile(
                icon: Icons.inventory_2_rounded,
                title: tr('Memory box'),
                subtitle: dueCount == 0
                    ? tr('Nothing due right now')
                    : tr('{n} questions due', {'n': dueCount}),
                onTap: () => context.push(
                  '/quiz',
                  extra: QuizConfig(
                    title: tr('Memory box'),
                    questions: (builder.due()..shuffle()).take(15).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ActionTile(
                icon: Icons.timer_rounded,
                title: tr('Test day'),
                subtitle: tr('20 questions, 45 minutes, pass at 15'),
                onTap: () => context.push('/exam'),
              ),
              const SizedBox(height: 10),
              ActionTile(
                icon: Icons.priority_high_rounded,
                title: tr('Weak spots'),
                subtitle: tr('{n} questions to firm up', {
                  'n': builder.weak().length,
                }),
                trailing: _proLock(ref),
                onTap: () {
                  if (!proAllowed(context, ref)) return;
                  context.push(
                    '/quiz',
                    extra: QuizConfig(
                      title: tr('Weak spots'),
                      questions: (builder.weak()..shuffle()).take(15).toList(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              ActionTile(
                icon: Icons.local_fire_department_rounded,
                title: tr('Challenge'),
                subtitle: tr('The hardest questions, 20 at a time'),
                trailing: _proLock(ref),
                onTap: () {
                  if (!proAllowed(context, ref)) return;
                  context.push(
                    '/quiz',
                    extra: QuizConfig(
                      title: tr('Challenge'),
                      questions: builder.challenge(Random()),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              ActionTile(
                icon: Icons.wb_twilight_rounded,
                title: tr('Question of the day'),
                subtitle: tr('One question, once a day'),
                onTap: () => context.push(
                  '/quiz',
                  extra: QuizConfig(
                    title: tr('Question of the day'),
                    questions: [builder.questionOfTheDay()],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Small lock shown on Pro features while purchases are on and Pro is not active.
Widget? _proLock(WidgetRef ref) => monetizationOn && !ref.watch(proProvider)
    ? const Icon(Icons.lock_outline_rounded, size: 18)
    : null;
