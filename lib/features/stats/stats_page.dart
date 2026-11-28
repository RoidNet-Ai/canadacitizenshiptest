import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/chapters.dart';
import '../../core/data/content_repository.dart';
import '../../core/engine/leitner.dart';
import '../../core/engine/readiness.dart';
import '../../core/store/stores.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../core/i18n/tr.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider);
    final content = ref.watch(contentProvider);
    final today = dayNumber(ref.watch(clockProvider)());
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final right = p.stats.values.fold(0, (a, s) => a + s.right);
    Widget stat(String v, String l) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(v, style: text.headlineSmall),
              Text(l, style: text.labelMedium),
            ],
          ),
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Progress')),
        actions: [
          IconButton(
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
        data: (c) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Row(
              children: [
                stat('${p.totalAnswered}', tr('answered')),
                const SizedBox(width: 10),
                stat(
                  p.totalAnswered == 0
                      ? '-'
                      : '${(right * 100 / p.stats.values.fold(0, (a, s) => a + s.seen)).round()}%',
                  tr('accuracy'),
                ),
                const SizedBox(width: 10),
                stat('${p.streak(today)}', tr('day streak')),
              ],
            ),
            SectionTitle(tr('Mastery by chapter')),
            for (final ch in chapters)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(ch.icon, size: 20, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ch.title, style: text.bodyMedium),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: mastery(c.inChapter(ch.id), p.stats),
                              minHeight: 8,
                              backgroundColor: scheme.outlineVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            SectionTitle(tr('Test day history')),
            if (p.exams.isEmpty)
              StateView(
                icon: Icons.fact_check_outlined,
                title: tr('No simulated tests yet.'),
                actionLabel: tr('Test day'),
                onAction: () => context.push('/exam'),
              )
            else
              for (final e in p.exams.reversed.take(10))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    e.passed
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: e.passed
                        ? AppColors.success(context)
                        : AppColors.maple_(context),
                  ),
                  title: Text(
                    '${e.score} / ${e.total}',
                    textDirection: TextDirection.ltr,
                  ),
                  subtitle: Text(
                    '${e.at.year}-${e.at.month.toString().padLeft(2, '0')}-${e.at.day.toString().padLeft(2, '0')} · ${formatDuration(e.seconds)}',
                    textDirection: TextDirection.ltr,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
