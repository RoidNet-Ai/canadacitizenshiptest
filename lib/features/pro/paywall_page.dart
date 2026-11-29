import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/config/iap_config.dart';
import '../../core/i18n/tr.dart';
import '../../core/purchases/purchases.dart';
import '../../core/services/telemetry.dart';
import '../../core/store/stores.dart';
import '../../core/theme/app_theme.dart';

/// Where a paywall was opened from. Used to pick the headline.
enum PaywallSource { onboarding, results, mock, feature, settings, welcome }

PaywallSource sourceFrom(String? s) => PaywallSource.values.firstWhere(
  (e) => e.name == s,
  orElse: () => PaywallSource.settings,
);

/// Full-screen paywall. The close button is always visible and works at once.
/// Closing the first paywall opens the one-time welcome offer, if one exists.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.source = PaywallSource.settings});
  final PaywallSource source;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  String? _selected;
  bool _busy = false;

  bool get _welcome => widget.source == PaywallSource.welcome;
  String? get _offering => _welcome ? IAPConfig.welcomeOffering : null;

  String _headline() => switch (widget.source) {
    PaywallSource.welcome => tr('A one-time welcome offer'),
    PaywallSource.mock => tr('You have used today\'s free mock test'),
    PaywallSource.feature => tr('Unlock this with Pro'),
    PaywallSource.results => tr('Keep your momentum going'),
    _ => tr('Study without limits'),
  };

  Future<void> _close() async {
    final prefs = ref.read(prefsProvider);
    final firstClose =
        !_welcome &&
        widget.source != PaywallSource.settings &&
        !(prefs.getBool(IAPConfig.welcomeShownKey) ?? false);
    if (firstClose) {
      final welcome = await ref.read(
        offersProvider(IAPConfig.welcomeOffering).future,
      );
      if (!mounted) return;
      if (welcome.isNotEmpty) {
        await prefs.setBool(IAPConfig.welcomeShownKey, true);
        if (!mounted) return;
        context.pushReplacement('/pro?from=welcome');
        return;
      }
    }
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  Future<void> _buy(List<ProOffer> offers) async {
    final id = _selected ?? _defaultId(offers);
    if (id == null) return;
    setState(() => _busy = true);
    Telemetry.log('purchase_start', {'product': id});
    final r = await ref.read(purchaseGatewayProvider).buy(id);
    Telemetry.log('purchase_result', {'product': id, 'result': r.name});
    if (!mounted) return;
    setState(() => _busy = false);
    switch (r) {
      case PurchaseOutcome.pro:
        _snack(tr('Pro is active. Thank you.'));
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      case PurchaseOutcome.cancelled:
        break;
      case PurchaseOutcome.failed:
        _snack(tr('The purchase did not go through. You were not charged.'));
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await ref.read(purchaseGatewayProvider).restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _snack(tr('Purchases restored.'));
      if (context.canPop()) context.pop();
    } else {
      _snack(tr('No purchases to restore.'));
    }
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  /// Highlighted plan: yearly when it exists, otherwise the monthly pass.
  String? _defaultId(List<ProOffer> o) {
    for (final k in [OfferKind.annual, OfferKind.monthly, OfferKind.lifetime]) {
      for (final x in o) {
        if (x.kind == k) return x.id;
      }
    }
    return o.isEmpty ? null : o.first.id;
  }

  String _title(ProOffer o) => switch (o.kind) {
    OfferKind.weekly => tr('1 week'),
    OfferKind.monthly => tr('1 month'),
    OfferKind.annual => tr('1 year'),
    OfferKind.lifetime => tr('Lifetime'),
    OfferKind.other => tr('Pro'),
  };

  String _sub(ProOffer o) {
    switch (o.kind) {
      case OfferKind.annual:
        final per = o.perMonth == null ? '' : '${o.perMonth}${tr('/month')}';
        return per;
      case OfferKind.weekly:
        return tr('One-time purchase. Does not renew.');
      case OfferKind.monthly:
        final per = o.perWeek == null ? '' : '${o.perWeek}${tr('/week')}';
        return [
          per,
          tr('One-time purchase. Does not renew.'),
        ].where((s) => s.isNotEmpty).join('\n');
      case OfferKind.lifetime:
        return tr('Pay once. Yours to keep.');
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final offers = ref.watch(offersProvider(_offering));
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            offers.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _unavailable(context),
              data: (list) {
                if (list.isEmpty) return _unavailable(context);
                final sel = _selected ?? _defaultId(list);
                final hl = _defaultId(list);
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
                        children: [
                          Text(
                            _headline(),
                            style: text.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(
                              'Support ongoing development and unlock unlimited mock tests, weak-spot drills, the Challenge tier and read-aloud.',
                            ),
                            textAlign: TextAlign.center,
                            style: text.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 20),
                          for (final b in [
                            tr('Support ongoing development'),
                            tr('Unlimited Test Day mock tests'),
                            tr('Weak-spot drills and the Challenge tier'),
                            tr('Read questions aloud'),
                            tr('Works offline, no account needed'),
                          ])
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.success(context),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(b, style: text.bodyLarge),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 16),
                          for (final o in list)
                            _PlanTile(
                              title: _title(o),
                              price: o.price,
                              sub: _sub(o),
                              selected: o.id == sel,
                              badge: o.id == hl && list.length > 1
                                  ? (_welcome
                                        ? tr('Welcome offer')
                                        : tr('Best value'))
                                  : null,
                              onTap: () => setState(() => _selected = o.id),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _busy ? null : () => _buy(list),
                            child: _busy
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(tr('Continue')),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _busy ? null : _restore,
                            child: Text(tr('Restore purchases')),
                          ),
                          Text(
                            list.any(
                                  (o) =>
                                      o.kind == OfferKind.annual ||
                                      o.kind == OfferKind.other,
                                )
                                ? tr(
                                    'Subscriptions renew automatically until you cancel in your Google Play or App Store settings. Payment is charged to your store account.',
                                  )
                                : tr(
                                    'Passes and lifetime access are one-time purchases. Nothing renews. Payment is charged to your store account.',
                                  ),
                            textAlign: TextAlign.center,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              TextButton(
                                onPressed: () => launchUrl(
                                  Uri.parse(AppConfig.termsOfUseUrl),
                                  mode: LaunchMode.externalApplication,
                                ),
                                child: Text(tr('Terms of use')),
                              ),
                              TextButton(
                                onPressed: () => launchUrl(
                                  Uri.parse(AppConfig.privacyPolicyUrl),
                                  mode: LaunchMode.externalApplication,
                                ),
                                child: Text(tr('Privacy policy')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                tooltip: tr('Close'),
                icon: const Icon(Icons.close_rounded),
                onPressed: _close,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unavailable(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tr('Purchases are not available right now.'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => ref.invalidate(offersProvider(_offering)),
            child: Text(tr('Try again')),
          ),
        ],
      ),
    ),
  );
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.title,
    required this.price,
    required this.sub,
    required this.selected,
    required this.onTap,
    this.badge,
  });
  final String title, price, sub;
  final bool selected;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? scheme.primary : scheme.outline,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title, style: text.titleMedium),
                          if (badge != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                badge!,
                                style: text.labelMedium?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(price, style: text.titleMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
