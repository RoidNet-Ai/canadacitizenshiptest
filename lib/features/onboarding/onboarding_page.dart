import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/store/stores.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/leaf_mark.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _goal = 20;
  DateTime? _date;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Center(child: LeafMark(size: 72, color: AppColors.maple_(context))),
            const SizedBox(height: 20),
            Text('Your road to citizenship', textAlign: TextAlign.center, style: text.headlineMedium),
            const SizedBox(height: 10),
            Text(
              'Learn the guide chapter by chapter, practise with the real test format and see your readiness grow. Works offline. No account needed.',
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 28),
            Text('Daily goal', style: text.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 10, label: Text('10')),
                ButtonSegment(value: 20, label: Text('20')),
                ButtonSegment(value: 40, label: Text('40')),
              ],
              selected: {_goal},
              onSelectionChanged: (v) => setState(() => _goal = v.first),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              icon: const Icon(Icons.event_rounded),
              label: Text(_date == null ? 'Set your test date (optional)' : 'Test date: ${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}'),
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  initialDate: now.add(const Duration(days: 30)),
                  firstDate: now,
                  lastDate: now.add(const Duration(days: 730)),
                );
                if (d != null) setState(() => _date = d);
              },
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () {
                ref.read(settingsProvider.notifier)
                  ..setDailyGoal(_goal)
                  ..setTestDate(_date)
                  ..completeOnboarding();
                context.go('/');
              },
              child: const Text('Start'),
            ),
            const SizedBox(height: 16),
            Text(
              'Independent study aid. Not affiliated with the Government of Canada or IRCC.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
