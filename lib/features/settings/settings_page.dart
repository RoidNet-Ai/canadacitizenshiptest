import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/store/stores.dart';
import '../../widgets/common.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const SectionTitle('Appearance'),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'system', label: Text('System')),
              ButtonSegment(value: 'light', label: Text('Light')),
              ButtonSegment(value: 'dark', label: Text('Dark')),
            ],
            selected: {s.themeCode},
            onSelectionChanged: (v) => n.setTheme(v.first),
          ),
          const SizedBox(height: 16),
          Text('Text size', style: Theme.of(context).textTheme.titleSmall),
          Slider(
            value: s.textScale,
            min: 0.9,
            max: 1.4,
            divisions: 5,
            label: '${(s.textScale * 100).round()}%',
            onChanged: n.setTextScale,
          ),
          const SectionTitle('Study plan'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Daily goal'),
            subtitle: Text('${s.dailyGoal} questions'),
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
            title: const Text('Test date'),
            subtitle: Text(s.testDate == null
                ? 'Not set'
                : '${s.testDate!.year}-${s.testDate!.month.toString().padLeft(2, '0')}-${s.testDate!.day.toString().padLeft(2, '0')}'),
            trailing: s.testDate == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () => n.setTestDate(null)),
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
          const SectionTitle('App'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text('Share this app'),
            onTap: () => SharePlus.instance.share(ShareParams(
                text: '${AppConfig.appName}: ${AppConfig.playStoreUrl}')),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star_outline_rounded),
            title: const Text('Rate the app'),
            onTap: () async {
              final r = InAppReview.instance;
              if (await r.isAvailable()) r.requestReview();
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy policy'),
            onTap: () => _open(AppConfig.privacyPolicyUrl),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of use'),
            onTap: () => _open(AppConfig.termsOfUseUrl),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mail_outline_rounded),
            title: const Text('Contact support'),
            onTap: () => _open('mailto:${AppConfig.supportEmail}'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('About and sources'),
            onTap: () => context.push('/about'),
          ),
          const SectionTitle('Data'),
          OutlinedButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Reset all progress?'),
                  content: const Text('This clears answers, streaks and test history on this device.'),
                  actions: [
                    TextButton(onPressed: () => c.pop(false), child: const Text('Cancel')),
                    TextButton(onPressed: () => c.pop(true), child: const Text('Reset')),
                  ],
                ),
              );
              if (ok == true) ref.read(progressProvider.notifier).reset();
            },
            child: const Text('Reset progress'),
          ),
        ],
      ),
    );
  }
}
