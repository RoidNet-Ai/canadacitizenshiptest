import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/content_repository.dart';
import '../../core/data/models.dart';
import '../../core/engine/leitner.dart';
import '../../core/engine/session.dart';
import '../../core/store/stores.dart';
import '../../widgets/common.dart';
import '../../widgets/quiz_parts.dart';
import '../quiz/results_page.dart';
import '../../core/config/iap_config.dart';
import '../../core/purchases/purchases.dart';
import '../../core/i18n/tr.dart';

/// Test-day simulator: 20 questions, 45 minutes, no feedback until the end.
class ExamPage extends ConsumerStatefulWidget {
  const ExamPage({super.key});

  @override
  ConsumerState<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends ConsumerState<ExamPage> {
  List<Presented>? _items;
  List<int?> _answers = [];
  int _index = 0;
  int _left = examMinutes * 60;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// With purchases on, free users get a set number of mock tests per day.
  void _gateThenStart(Content content) {
    if (monetizationOn && !ref.read(proProvider)) {
      final prefs = ref.read(prefsProvider);
      final today = dayNumber(ref.read(clockProvider)());
      final sameDay = prefs.getInt(IAPConfig.mockDayKey) == today;
      final used = sameDay ? (prefs.getInt(IAPConfig.mockCountKey) ?? 0) : 0;
      if (used >= IAPConfig.freeMocksPerDay) {
        context.push('/pro?from=mock');
        return;
      }
      prefs.setInt(IAPConfig.mockDayKey, today);
      prefs.setInt(IAPConfig.mockCountKey, used + 1);
    }
    _start(content);
  }

  void _start(Content content) {
    final rnd = Random();
    final stats = ref.read(progressProvider).stats;
    final today = dayNumber(ref.read(clockProvider)());
    final qs = SessionBuilder(content, stats, today).exam(rnd);
    setState(() {
      _items = [for (final q in qs) Presented.of(q, rnd)];
      _answers = List.filled(qs.length, null);
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left <= 1) {
        _finish();
      } else {
        setState(() => _left--);
      }
    });
  }

  void _finish() {
    _timer?.cancel();
    final items = _items!;
    final notifier = ref.read(progressProvider.notifier);
    final wrong = <String>[];
    for (var i = 0; i < items.length; i++) {
      final ok = _answers[i] == items[i].correctIndex;
      notifier.record(items[i].question.id, correct: ok);
      if (!ok) wrong.add(items[i].question.id);
    }
    final used = examMinutes * 60 - _left;
    notifier.addExam(
      ExamResult(
        at: ref.read(clockProvider)(),
        score: items.length - wrong.length,
        total: items.length,
        seconds: used,
        wrongIds: wrong,
      ),
    );
    context.pushReplacement(
      '/results',
      extra: SessionOutcome(
        title: tr('Test day'),
        items: items,
        answers: _answers,
        seconds: used,
        isExam: true,
      ),
    );
  }

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('Leave the test?')),
        content: Text(tr('Your answers in this attempt will be lost.')),
        actions: [
          TextButton(
            onPressed: () => c.pop(false),
            child: Text(tr('Keep going')),
          ),
          TextButton(onPressed: () => c.pop(true), child: Text(tr('Leave'))),
        ],
      ),
    );
    if (leave == true && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items == null) {
      final content = ref.watch(contentProvider);
      return Scaffold(
        appBar: AppBar(title: Text(tr('Test day'))),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Just like the real thing'),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              for (final line in [
                tr('{n} questions, multiple choice and true or false', {
                  'n': examQuestions,
                }),
                tr('{n} minutes on the clock', {'n': examMinutes}),
                tr('{n} right answers to pass', {'n': examPassMark}),
                tr('Answers show only at the end'),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(line)),
                    ],
                  ),
                ),
              const Spacer(),
              content.when(
                data: (c) => FilledButton(
                  onPressed: () => _gateThenStart(c),
                  child: Text(tr('Start test')),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Column(
                  children: [
                    Text(tr('Could not load questions.')),
                    TextButton(
                      onPressed: () => ref.invalidate(contentProvider),
                      child: Text(tr('Try again')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    final cur = items[_index];
    final picked = _answers[_index];
    final last = _index == items.length - 1;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tr('Question {i} of {n}', {'i': _index + 1, 'n': items.length}),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmExit,
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Center(
                child: Text(
                  formatDuration(_left),
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  children: [
                    QuestionHeader(cur.question),
                    const SizedBox(height: 20),
                    for (var i = 0; i < cur.options.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: OptionTile(
                          letter: String.fromCharCode(65 + i),
                          text: cur.options[i],
                          state: picked == i
                              ? OptionState.selected
                              : OptionState.idle,
                          onTap: () => setState(() => _answers[_index] = i),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Row(
                  children: [
                    if (_index > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _index--),
                          child: Text(tr('Back')),
                        ),
                      ),
                    if (_index > 0) const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: picked == null
                            ? null
                            : last
                            ? _finish
                            : () => setState(() => _index++),
                        child: Text(last ? tr('Finish') : tr('Next')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
