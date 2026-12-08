import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/store/stores.dart';
import '../../widgets/common.dart';
import '../../core/ads/ads.dart';
import '../../core/i18n/tr.dart';
import '../../core/purchases/purchases.dart';
import '../../core/services/reminder_service.dart';

import '../../core/widgets/roidnet_settings_section.dart';
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Settings'))),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          SectionTitle(tr('Language')),
          DropdownButtonFormField<String>(
            initialValue: s.language,
            items: [
              DropdownMenuItem(value: 'system', child: Text(tr('Auto'))),
              for (final l in Lang.ui)
                DropdownMenuItem(value: l.$1, child: Text(l.$2)),
            ],
            onChanged: (v) => v == null ? null : n.setLanguage(v),
          ),
          if (Lang.code != 'en' && Lang.code != 'fr') ...[
            SizedBox(height: 8),
            Text(
              tr(
                'Questions stay in English and French. Menus and buttons use your language.',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              tr('Translations are new. Tell us if something reads wrong.'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          SectionTitle(tr('Appearance')),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'system', label: Text(tr('System'))),
              ButtonSegment(value: 'light', label: Text(tr('Light'))),
              ButtonSegment(value: 'dark', label: Text(tr('Dark'))),
            ],
            selected: {s.themeCode},
            onSelectionChanged: (v) => n.setTheme(v.first),
          ),
          const SizedBox(height: 16),
          Text(tr('Text size'), style: Theme.of(context).textTheme.titleSmall),
          Slider(
            value: s.textScale,
            min: 0.9,
            max: 1.4,
            divisions: 5,
            label: '${(s.textScale * 100).round()}%',
            onChanged: n.setTextScale,
          ),
          SectionTitle(tr('Study plan')),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Daily goal')),
            subtitle: Text(tr('{n} questions', {'n': s.dailyGoal})),
            trailing: SizedBox(
              width: 200,
              child: Slider(
                value: s.dailyGoal.toDouble(),
                min: 5,
                max: 60,
                divisions: 11,
                onChanged: (v) => n.setDailyGoal(v.round()),
              ),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Test date')),
            subtitle: Text(
              s.testDate == null
                  ? tr('Not set')
                  : '${s.testDate!.year}-${s.testDate!.month.toString().padLeft(2, '0')}-${s.testDate!.day.toString().padLeft(2, '0')}',
            ),
            trailing: s.testDate == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () => n.setTestDate(null),
                  ),
            onTap: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                context: context,
                initialDate: s.testDate ?? now.add(const Duration(days: 30)),
                firstDate: now,
                lastDate: now.add(const Duration(days: 730)),
              );
              if (d != null) n.setTestDate(d);
            },
          ),
          SectionTitle(tr('App')),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.ios_share_rounded),
            title: Text(tr('Share this app')),
            onTap: () {
              final box = context.findRenderObject() as RenderBox?;
              SharePlus.instance.share(
                ShareParams(
                  text: '${AppConfig.appName}: ${AppConfig.playStoreUrl}',
                  sharePositionOrigin: box == null
                      ? null
                      : box.localToGlobal(Offset.zero) & box.size,
                ),
              );
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star_outline_rounded),
            title: Text(tr('Rate the app')),
            onTap: () async {
              final r = InAppReview.instance;
              if (await r.isAvailable()) r.requestReview();
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(tr('Privacy policy')),
            onTap: () => _open(AppConfig.privacyPolicyUrl),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(tr('Terms of use')),
            onTap: () => _open(AppConfig.termsOfUseUrl),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mail_outline_rounded),
            title: Text(tr('Contact support')),
            onTap: () => _open('mailto:${AppConfig.supportEmail}'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(tr('About and sources')),
            onTap: () => context.push('/about'),
          ),
          SectionTitle(tr('Reminder')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Daily study reminder')),
            subtitle: Text(
              tr('Off until you turn it on. Stays on this device.'),
            ),
            value: s.reminderOn,
            onChanged: (on) async {
              final svc = ref.read(reminderServiceProvider);
              if (!on) {
                await svc.cancel();
                n.setReminder(on: false);
                return;
              }
              if (!await svc.requestPermission()) return;
              await svc.scheduleDaily(s.reminderMinutes, s.dailyGoal);
              n.setReminder(on: true);
            },
          ),
          if (s.reminderOn)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule_rounded),
              title: Text(tr('Reminder time')),
              trailing: Text(
                TimeOfDay(
                  hour: s.reminderMinutes ~/ 60,
                  minute: s.reminderMinutes % 60,
                ).format(context),
              ),
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: s.reminderMinutes ~/ 60,
                    minute: s.reminderMinutes % 60,
                  ),
                );
                if (t == null) return;
                final m = t.hour * 60 + t.minute;
                await ref
                    .read(reminderServiceProvider)
                    .scheduleDaily(m, s.dailyGoal);
                n.setReminder(on: true, minutes: m);
              },
            ),
          if (monetizationOn) ...[
            SectionTitle(tr('Pro')),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.workspace_premium_rounded),
              title: Text(
                ref.watch(proProvider)
                    ? tr('Pro is active')
                    : tr('Support ongoing development and unlock everything'),
              ),
              onTap: ref.watch(proProvider)
                  ? null
                  : () => context.push('/pro?from=settings'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.restore_rounded),
              title: Text(tr('Restore purchases')),
              onTap: () async {
                final ok = await ref.read(purchaseGatewayProvider).restore();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? tr('Purchases restored.')
                            : tr('No purchases to restore.'),
                      ),
                    ),
                  );
                }
              },
            ),
          ],
          FutureBuilder<bool>(
            future: AdService.privacyOptionsRequired(),
            builder: (c, snap) => snap.data == true
                ? ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(tr('Ad privacy options')),
                    onTap: AdService.showPrivacyOptions,
                  )
                : const SizedBox.shrink(),
          ),
          SectionTitle(tr('Data')),
          OutlinedButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(tr('Reset all progress?')),
                  content: Text(
                    tr(
                      'This clears answers, streaks and test history on this device.',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => c.pop(false),
                      child: Text(tr('Cancel')),
                    ),
                    TextButton(
                      onPressed: () => c.pop(true),
                      child: Text(tr('Reset')),
                    ),
                  ],
                ),
              );
              if (ok == true) ref.read(progressProvider.notifier).reset();
            },
            child: Text(tr('Reset progress')),
          ),
          const SizedBox(height: 12),
          RoidnetSettingsSection(skip: {'privacy', 'rate', 'share', 'terms'}),
        ],
      ),
    );
  }
}
