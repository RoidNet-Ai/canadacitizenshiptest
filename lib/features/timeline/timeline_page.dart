import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/content_repository.dart';
import '../../core/data/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/tr.dart';
import '../../widgets/common.dart';

class TimelinePage extends ConsumerStatefulWidget {
  const TimelinePage({super.key});

  @override
  ConsumerState<TimelinePage> createState() => _TimelinePageState();
}

class _TimelinePageState extends ConsumerState<TimelinePage> {
  bool _game = false;
  List<TimelineEvent> _round = [];
  final List<TimelineEvent> _picked = [];
  bool _checked = false;

  void _newRound(List<TimelineEvent> all) {
    final pool = [...all]..shuffle(Random());
    final seen = <int>{};
    _round = [
      for (final e in pool)
        if (seen.add(e.year)) e,
    ].take(4).toList();
    _picked.clear();
    _checked = false;
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Timeline'))),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StateView(
          icon: Icons.cloud_off_rounded,
          title: tr('Could not load content.'),
          actionLabel: tr('Try again'),
          onAction: () => ref.invalidate(contentProvider),
        ),
        data: (c) {
          final events = [...c.timeline]
            ..sort((a, b) => a.year.compareTo(b.year));
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(tr('Browse'))),
                    ButtonSegment(value: true, label: Text(tr('Order game'))),
                  ],
                  selected: {_game},
                  onSelectionChanged: (s) => setState(() {
                    _game = s.first;
                    if (_game) _newRound(c.timeline);
                  }),
                ),
              ),
              Expanded(
                child: _game
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        children: [
                          Text(
                            tr('Tap the events from earliest to latest.'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          for (final e in _round)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: OutlinedButton(
                                onPressed: _picked.contains(e) || _checked
                                    ? null
                                    : () => setState(() {
                                        _picked.add(e);
                                        if (_picked.length == _round.length) {
                                          _checked = true;
                                        }
                                      }),
                                child: Row(
                                  children: [
                                    if (_picked.contains(e))
                                      CircleAvatar(
                                        radius: 12,
                                        child: Text(
                                          '${_picked.indexOf(e) + 1}',
                                        ),
                                      ),
                                    if (_picked.contains(e))
                                      const SizedBox(width: 10),
                                    Expanded(child: Text(e.title)),
                                    if (_checked)
                                      Text(
                                        '${e.year}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          if (_checked) ...[
                            Builder(
                              builder: (_) {
                                final ok = [
                                  for (var i = 1; i < _picked.length; i++)
                                    _picked[i].year >= _picked[i - 1].year,
                                ].every((x) => x);
                                return Text(
                                  ok
                                      ? tr('Correct order.')
                                      : tr('Not quite. Years are shown above.'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: ok
                                        ? AppColors.success(context)
                                        : AppColors.maple_(context),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: () =>
                                  setState(() => _newRound(c.timeline)),
                              child: Text(tr('Next round')),
                            ),
                          ],
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: events.length,
                        itemBuilder: (context, i) {
                          final e = events[i];
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  width: 64,
                                  child: Text(
                                    '${e.year}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: scheme.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                                Container(
                                  width: 2,
                                  color: scheme.outlineVariant,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 18),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          e.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        Text(e.detail),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
