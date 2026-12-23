import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/chapters.dart';
import '../../core/data/content_repository.dart';
import '../../core/i18n/tr.dart';
import '../../core/purchases/purchases.dart';
import '../../core/services/tts_service.dart';
import '../../widgets/common.dart';

/// One short lesson per chapter, built from the chapter's key facts.
class LessonsPage extends ConsumerWidget {
  const LessonsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Lessons'))),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StateView(
          icon: Icons.cloud_off_rounded,
          title: tr('Could not load content.'),
          actionLabel: tr('Try again'),
          onAction: () => ref.invalidate(contentProvider),
        ),
        data: (c) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            for (final ch in chapters) ...[
              ActionTile(
                icon: Icons.menu_book_rounded,
                title: ch.title,
                subtitle: tr('{n} key points', {'n': c.factsIn(ch.id).length}),
                onTap: () => context.push('/lesson/${ch.id}'),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class LessonPage extends ConsumerWidget {
  const LessonPage(this.chapterId, {super.key});

  final String chapterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider);
    final ch = chapterById(chapterId);
    return Scaffold(
      appBar: AppBar(
        title: Text(ch.title),
        actions: [
          IconButton(
            tooltip: tr('Listen to lesson'),
            icon: const Icon(Icons.headphones_rounded),
            onPressed: () {
              final facts = content.value?.factsIn(chapterId) ?? const [];
              if (facts.isEmpty || !proAllowed(context, ref)) return;
              final text = [
                ch.title,
                for (final f in facts) '${f.title}. ${f.body}',
              ].join('\n');
              ref
                  .read(ttsProvider)
                  .speak(text, lang: Lang.contentFor(Lang.code));
            },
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
          final facts = c.factsIn(chapterId);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              for (final f in facts)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Directionality(textDirection: TextDirection.ltr, child: Text(
                          f.body,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(height: 1.45),
                        )),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => context.push('/chapter/$chapterId'),
                child: Text(tr('Practice this chapter')),
              ),
            ],
          );
        },
      ),
    );
  }
}
