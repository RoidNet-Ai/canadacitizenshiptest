import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/chapters.dart';
import '../../core/data/content_repository.dart';
import '../../core/engine/readiness.dart';
import '../../core/store/stores.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/rings.dart';
import '../quiz/quiz_page.dart';
import '../../core/i18n/tr.dart';
import '../../widgets/common.dart';

/// The journey: eleven chapter stops along a winding trail.
class PathPage extends ConsumerWidget {
  const PathPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider);
    final stats = ref.watch(progressProvider).stats;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Your path'))),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StateView(
          icon: Icons.cloud_off_rounded,
          title: tr('Could not load content.'),
          actionLabel: tr('Try again'),
          onAction: () => ref.invalidate(contentProvider),
        ),
        data: (c) => ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          itemCount: chapters.length,
          itemBuilder: (context, i) {
            final ch = chapters[i];
            final qs = c.inChapter(ch.id);
            final m = mastery(qs, stats);
            final left = i.isEven;
            final node = Column(
              children: [
                ProgressRing(
                  value: m,
                  size: 76,
                  stroke: 7,
                  color: m >= 0.8 ? AppColors.success(context) : scheme.primary,
                  child: Icon(ch.icon, color: scheme.primary),
                ),
              ],
            );
            final label = Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  crossAxisAlignment: left
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${i + 1}. ${ch.title}',
                      textAlign: left ? TextAlign.start : TextAlign.end,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      tr('{n} questions, {p}% mastered', {
                        'n': qs.length,
                        'p': (m * 100).round(),
                      }),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
            return Padding(
              padding: EdgeInsets.only(
                bottom: 18,
                left: left ? 0 : 36,
                right: left ? 36 : 0,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => context.push('/chapter/${ch.id}'),
                child: Row(children: left ? [node, label] : [label, node]),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A chapter hub: facts to read, then a round of questions.
class ChapterPage extends ConsumerWidget {
  const ChapterPage({super.key, required this.chapterId});

  final String chapterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ch = chapterById(chapterId);
    final content = ref.watch(contentProvider);
    return Scaffold(
      appBar: AppBar(title: Text(ch.title)),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StateView(
          icon: Icons.cloud_off_rounded,
          title: tr('Could not load content.'),
          actionLabel: tr('Try again'),
          onAction: () => ref.invalidate(contentProvider),
        ),
        data: (c) {
          final facts = c.factsIn(chapterId);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(ch.blurb, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.push(
                  '/quiz',
                  extra: QuizConfig(
                    title: ch.title,
                    questions: (c.inChapter(
                      chapterId,
                    )..shuffle(Random())).take(10).toList(),
                  ),
                ),
                child: Text(tr('Practice 10 questions')),
              ),
              const SizedBox(height: 16),
              for (final f in facts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Directionality(textDirection: TextDirection.ltr, child: Text(f.body, style: const TextStyle(height: 1.4))),
                        ],
                      ),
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
