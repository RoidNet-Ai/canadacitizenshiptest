import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../widgets/common.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    Widget link(String label, String url) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.open_in_new_rounded),
          title: Text(label),
          onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('About and sources')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'This app is an independent study aid. It is not affiliated '
                'with, endorsed by or connected to the Government of Canada or '
                'Immigration, Refugees and Citizenship Canada (IRCC). It does '
                'not provide legal or immigration advice.\n\n'
                'All questions are original and written from facts in the '
                'public study guide, Discover Canada. The official guide and '
                'test rules are the final authority.',
                style: TextStyle(height: 1.45),
              ),
            ),
          ),
          const SectionTitle('Time-sensitive facts'),
          const Text(
            'Some facts change, such as the number of electoral districts, '
            'office holders and fees. Items marked as time-sensitive match '
            'the guide as published. Always check the official pages.',
            style: TextStyle(height: 1.45),
          ),
          const SectionTitle('Official sources'),
          link('Discover Canada study guide', AppConfig.studyGuideUrl),
          link('About the citizenship test', AppConfig.testInfoUrl),
          link('Oath of Citizenship', AppConfig.oathUrl),
          link('Elections Canada', AppConfig.electionsUrl),
          const SectionTitle('Version'),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (c, s) => Text(s.hasData
                ? '${AppConfig.appName} ${s.data!.version} (${s.data!.buildNumber})'
                : AppConfig.appName),
          ),
        ],
      ),
    );
  }
}
