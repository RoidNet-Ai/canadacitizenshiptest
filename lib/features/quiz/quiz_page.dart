import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/tr.dart';

import 'package:material_ui/material_ui.dart';

import '../../core/data/models.dart';
import '../../core/store/stores.dart';
import '../../widgets/quiz_parts.dart';
import 'results_page.dart';
import '../../core/purchases/purchases.dart';
import '../../core/services/tts_service.dart';

/// What a study round contains.
class QuizConfig {
  const QuizConfig({required this.title, required this.questions});

  final String title;
  final List<Question> questions;
}

/// Practice round with instant feedback after every answer.
class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key, required this.config});

  final QuizConfig config;

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  late final List<Presented> _items;
  late final List<int?> _answers;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    final rnd = Random();
    _items = [for (final q in widget.config.questions) Presented.of(q, rnd)];
    _answers = List.filled(_items.length, null);
  }

  Presented get _current => _items[_index];
  int? get _picked => _answers[_index];

  void _pick(int option) {
    if (_picked != null) return;
    setState(() => _answers[_index] = option);
    ref
        .read(progressProvider.notifier)
        .record(_current.question.id, correct: option == _current.correctIndex);
  }

  void _next() {
    if (_index == _items.length - 1) {
      context.pushReplacement(
        '/results',
        extra: SessionOutcome(
          title: widget.config.title,
          items: _items,
          answers: _answers,
        ),
      );
    } else {
      setState(() => _index++);
    }
  }

  OptionState _stateOf(int i) {
    final picked = _picked;
    if (picked == null) return OptionState.idle;
    if (i == _current.correctIndex) return OptionState.correct;
    if (i == picked) return OptionState.wrong;
    return OptionState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    final last = _index == _items.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.config.title),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: tr('Read aloud'),
            icon: const Icon(Icons.volume_up_rounded),
            onPressed: () {
              if (!proAllowed(context, ref)) return;
              final p = _current;
              final spoken = [
                tr(p.question.text),
                for (var i = 0; i < p.options.length; i++) tr(p.options[i]),
              ].join('. ');
              ref.read(ttsProvider).speak(spoken, lang: Lang.code);
            },
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Text(
                tr('{i} of {n}', {'i': _index + 1, 'n': _items.length}),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_index + (picked == null ? 0 : 1)) / _items.length,
            minHeight: 4,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                children: [
                  QuestionHeader(_current.question),
                  const SizedBox(height: 20),
                  for (var i = 0; i < _current.options.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: OptionTile(
                        letter: String.fromCharCode(65 + i),
                        text: _current.options[i],
                        state: _stateOf(i),
                        onTap: picked == null ? () => _pick(i) : null,
                      ),
                    ),
                  if (picked != null) ...[
                    const SizedBox(height: 6),
                    ExplanationCard(
                      question: _current.question,
                      correct: picked == _current.correctIndex,
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: FilledButton(
                onPressed: picked == null ? null : _next,
                child: Text(last ? tr('See results') : tr('Next')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
