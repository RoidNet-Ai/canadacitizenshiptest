import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/tr.dart';
import '../../core/purchases/purchases.dart';
import '../../core/services/tts_service.dart';
import '../../core/store/stores.dart';
import '../../widgets/common.dart';
import '../../core/data/content_repository.dart';

class GlossaryTerm {
  const GlossaryTerm(this.term, this.definition);
  final String term;
  final String definition;
}

final glossaryProvider = FutureProvider<List<GlossaryTerm>>((ref) async {
  final lang = ref.watch(languageProvider);
  final dir = Lang.contentFor(lang) == 'fr' ? 'assets/data/fr' : 'assets/data';
  final raw = await rootBundle.loadString('$dir/glossary.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return [
    for (final m in list) GlossaryTerm(m['t'] as String, m['d'] as String),
  ]..sort((a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()));
});

class GlossaryPage extends ConsumerStatefulWidget {
  const GlossaryPage({super.key});

  @override
  ConsumerState<GlossaryPage> createState() => _GlossaryPageState();
}

class _GlossaryPageState extends ConsumerState<GlossaryPage> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final terms = ref.watch(glossaryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Glossary'))),
      body: terms.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StateView(
          icon: Icons.cloud_off_rounded,
          title: tr('Could not load content.'),
          actionLabel: tr('Try again'),
          onAction: () => ref.invalidate(contentProvider),
        ),
        data: (all) {
          final q = _q.trim().toLowerCase();
          final shown = q.isEmpty
              ? all
              : all
                    .where(
                      (t) =>
                          t.term.toLowerCase().contains(q) ||
                          t.definition.toLowerCase().contains(q),
                    )
                    .toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: tr('Search terms'),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: shown.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final t = shown[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Directionality(textDirection: TextDirection.ltr, child: Text(
                        t.term,
                        style: Theme.of(context).textTheme.titleMedium,
                      )),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Directionality(textDirection: TextDirection.ltr, child: Text(t.definition)),
                      ),
                      trailing: IconButton(
                        tooltip: tr('Read aloud'),
                        icon: const Icon(Icons.volume_up_rounded),
                        onPressed: () {
                          if (!proAllowed(context, ref)) return;
                          ref
                              .read(ttsProvider)
                              .speak(
                                '${t.term}. ${t.definition}',
                                lang: Lang.contentFor(Lang.code),
                              );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
