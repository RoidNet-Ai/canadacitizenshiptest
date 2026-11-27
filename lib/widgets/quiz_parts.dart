import 'package:material_ui/material_ui.dart';

import '../core/data/models.dart';
import '../core/theme/app_theme.dart';
import 'common.dart';
import '../core/i18n/tr.dart';

enum OptionState { idle, selected, correct, wrong, dimmed }

class QuestionHeader extends StatelessWidget {
  const QuestionHeader(this.question, {super.key});

  final Question question;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(children: [Flexible(child: ChapterChip(question.chapter))]),
      const SizedBox(height: 16),
      // Questions are English or French: keep them left-to-right in RTL UIs.
      SizedBox(
        width: double.infinity,
        child: Text(
          question.text,
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(height: 1.25),
        ),
      ),
      if (question.isTrueFalse)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            tr('True or false?'),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
    ],
  );
}

class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (
      Color border,
      Color fill,
      IconData? icon,
      Color iconColor,
    ) = switch (state) {
      OptionState.correct => (
        AppColors.success(context),
        AppColors.success(context).withValues(alpha: 0.14),
        Icons.check_circle_rounded,
        AppColors.success(context),
      ),
      OptionState.wrong => (
        AppColors.maple_(context),
        AppColors.maple_(context).withValues(alpha: 0.12),
        Icons.cancel_rounded,
        AppColors.maple_(context),
      ),
      OptionState.selected => (
        scheme.primary,
        AppColors.tint(context),
        null,
        scheme.primary,
      ),
      _ => (
        scheme.outlineVariant,
        scheme.surfaceContainerHigh,
        null,
        scheme.primary,
      ),
    };
    return Opacity(
      opacity: state == OptionState.dimmed ? 0.55 : 1,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: border,
            width: state == OptionState.idle || state == OptionState.dimmed
                ? 1
                : 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: scheme.surface,
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, color: iconColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ExplanationCard extends StatelessWidget {
  const ExplanationCard({
    super.key,
    required this.question,
    required this.correct,
  });

  final Question question;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final color = correct
        ? AppColors.success(context)
        : AppColors.maple_(context);
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    correct ? Icons.check_circle_rounded : Icons.info_rounded,
                    color: color,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    correct ? tr('Correct') : tr('Not quite'),
                    style: text.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (!correct) ...[
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: tr('Answer: ')),
                      TextSpan(
                        text: question.correct,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                question.explanation,
                style: text.bodyMedium?.copyWith(height: 1.4),
              ),
              if (question.volatile) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.update_rounded,
                      size: 18,
                      color: AppColors.gold(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr(
                          'This fact can change. It matches the study guide as published. Check the official site for updates.',
                        ),
                        style: text.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
