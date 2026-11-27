import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/telemetry.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ads.dart';
import '../../core/config/iap_config.dart';
import '../../core/purchases/purchases.dart';
import '../../core/store/stores.dart';
import '../quiz/results_page.dart';

/// Wraps the results screen with the monetization moments:
/// a one-time paywall after the very first finished session (the first value
/// moment), and spaced interstitials after practice rounds. Never after a mock test.
class ResultsHooks extends ConsumerStatefulWidget {
  const ResultsHooks({super.key, required this.outcome});
  final SessionOutcome outcome;

  @override
  ConsumerState<ResultsHooks> createState() => _ResultsHooksState();
}

class _ResultsHooksState extends ConsumerState<ResultsHooks> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Telemetry.log(widget.outcome.isExam ? 'exam_complete' : 'round_complete', {'score': widget.outcome.score, 'total': widget.outcome.items.length});
      final pro = ref.read(proProvider);
      if (pro) return;
      final prefs = ref.read(prefsProvider);
      if (monetizationOn &&
          !(prefs.getBool(IAPConfig.resultsPaywallKey) ?? false)) {
        prefs.setBool(IAPConfig.resultsPaywallKey, true);
        context.push('/pro?from=results');
        return;
      }
      if (!widget.outcome.isExam) AdService.roundFinished(pro: pro);
    });
  }

  @override
  Widget build(BuildContext context) => ResultsPage(outcome: widget.outcome);
}
