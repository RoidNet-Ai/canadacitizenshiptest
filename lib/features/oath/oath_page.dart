import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../widgets/common.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../core/i18n/tr.dart';

/// Wording of the Oath of Citizenship as published by IRCC.
String oathText() => tr(
  'I swear (or affirm) that I will be faithful and bear true allegiance to His Majesty King Charles the Third, King of Canada, His Heirs and Successors, and that I will faithfully observe the laws of Canada including the Constitution, which recognizes and affirms the Aboriginal and treaty rights of First Nations, Inuit and Métis peoples, and fulfil my duties as a Canadian citizen.',
);

class OathPage extends StatefulWidget {
  const OathPage({super.key});

  @override
  State<OathPage> createState() => _OathPageState();
}

class _OathPageState extends State<OathPage> {
  double _hide = 0; // 0..1 share of words hidden

  @override
  Widget build(BuildContext context) {
    final words = oathText().split(' ');
    final scheme = Theme.of(context).colorScheme;
    final spans = <InlineSpan>[];
    for (var i = 0; i < words.length; i++) {
      // Deterministic spread: hide every word whose rank falls below the slider.
      final hidden = ((i * 37) % words.length) / words.length < _hide;
      spans.add(
        TextSpan(
          text: hidden
              ? '${'_' * words[i].length.clamp(3, 9)} '
              : '${words[i]} ',
          style: hidden
              ? TextStyle(color: scheme.primary, fontWeight: FontWeight.w800)
              : null,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(tr('Oath practice'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SectionTitle(tr('Hide words')),
          Slider(
            value: _hide,
            divisions: 10,
            label: '${(_hide * 100).round()}%',
            onChanged: (v) => setState(() => _hide = v),
          ),
          Text(
            tr(
              'Say it aloud, then slide to hide more words. At 100% you recite it from memory.',
            ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text.rich(
                TextSpan(children: spans),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => launchUrl(
              Uri.parse(AppConfig.oathUrl),
              mode: LaunchMode.externalApplication,
            ),
            child: Text(tr('Check the official wording')),
          ),
        ],
      ),
    );
  }
}
