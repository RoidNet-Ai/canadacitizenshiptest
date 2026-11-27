import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/tr.dart';
import '../../core/purchases/purchases.dart';
import '../../core/store/stores.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/leaf_mark.dart';

/// Four short screens: promise, how it works, what it adapts to, then goal and date.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pages = PageController();
  int _page = 0;
  int _goal = 20;
  DateTime? _date;
  static const _last = 3;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _last) {
      _pages.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      return;
    }
    ref.read(settingsProvider.notifier)
      ..setDailyGoal(_goal)
      ..setTestDate(_date)
      ..completeOnboarding();
    // Value first, then the paywall. Its close button leads to the app.
    context.go(
      monetizationOn && !ref.read(proProvider) ? '/pro?from=onboarding' : '/',
    );
  }

  Widget _hero(BuildContext context, IconData icon, String title, String body) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: AppColors.maple_(context)),
          const SizedBox(height: 20),
          Text(title, textAlign: TextAlign.center, style: text.headlineMedium),
          const SizedBox(height: 10),
          Text(
            body,
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LeafMark(size: 72, color: AppColors.maple_(context)),
                        const SizedBox(height: 20),
                        Text(
                          tr('Your road to citizenship'),
                          textAlign: TextAlign.center,
                          style: text.headlineMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tr(
                            'Learn the guide chapter by chapter, practise with the real test format and see your readiness grow. Works offline. No account needed.',
                          ),
                          textAlign: TextAlign.center,
                          style: text.bodyLarge?.copyWith(height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  _hero(
                    context,
                    Icons.timer_outlined,
                    tr('Practise the real test'),
                    tr(
                      'Test Day gives you 20 questions and 45 minutes, the same format as the official test. You need 15 correct.',
                    ),
                  ),
                  _hero(
                    context,
                    Icons.psychology_alt_outlined,
                    tr('It remembers what you miss'),
                    tr(
                      'Missed questions come back right before you would forget them, and your readiness estimate shows when you are ready.',
                    ),
                  ),
                  ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        tr('Make it yours'),
                        textAlign: TextAlign.center,
                        style: text.headlineMedium,
                      ),
                      const SizedBox(height: 28),
                      Text(tr('Daily goal'), style: text.titleMedium),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        segments: [
                          ButtonSegment(value: 10, label: Text(tr('10'))),
                          ButtonSegment(value: 20, label: Text(tr('20'))),
                          ButtonSegment(value: 40, label: Text(tr('40'))),
                        ],
                        selected: {_goal},
                        onSelectionChanged: (v) =>
                            setState(() => _goal = v.first),
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.event_rounded),
                        label: Text(
                          _date == null
                              ? tr('Set your test date (optional)')
                              : '${tr('Test date')}: ${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}',
                        ),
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
                    ],
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i <= _last; i++)
                  Container(
                    margin: const EdgeInsets.all(4),
                    width: i == _page ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? scheme.primary
                          : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_page == _last ? tr('Start') : tr('Next')),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text(
                tr(
                  'Independent study aid. Not affiliated with the Government of Canada or IRCC.',
                ),
                textAlign: TextAlign.center,
                style: text.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
