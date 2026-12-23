import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/chapters.dart';
import '../../core/data/content_repository.dart';
import '../../widgets/common.dart';
import '../../core/i18n/tr.dart';

class CardsPage extends ConsumerStatefulWidget {
  const CardsPage({super.key});

  @override
  ConsumerState<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends ConsumerState<CardsPage> {
  int _i = 0;
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Flashcards'))),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StateView(
          icon: Icons.cloud_off_rounded,
          title: tr('Could not load content.'),
          actionLabel: tr('Try again'),
          onAction: () => ref.invalidate(contentProvider),
        ),
        data: (c) {
          final f = c.facts[_i % c.facts.length];
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _flipped = !_flipped),
                    child: Card(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ChapterChip(f.chapter),
                              const SizedBox(height: 20),
                              Directionality(textDirection: TextDirection.ltr, child: Text(
                                _flipped ? f.body : f.title,
                                textAlign: TextAlign.center,
                                style: _flipped
                                    ? Theme.of(context).textTheme.titleMedium
                                          ?.copyWith(height: 1.4)
                                    : Theme.of(context).textTheme.headlineSmall,
                              )),
                              const SizedBox(height: 20),
                              Text(
                                _flipped ? '' : tr('Tap to flip'),
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() {
                          _i = (_i - 1) % c.facts.length;
                          _flipped = false;
                        }),
                        child: Text(tr('Previous')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => setState(() {
                          _i = (_i + 1) % c.facts.length;
                          _flipped = false;
                        }),
                        child: Text(tr('Next')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${tr('{i} of {n}', {'i': (_i % c.facts.length) + 1, 'n': c.facts.length})} · ${chapterById(f.chapter).title}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
