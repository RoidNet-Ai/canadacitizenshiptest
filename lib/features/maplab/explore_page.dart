import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/common.dart';
import '../../core/i18n/tr.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('Explore'))),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        ActionTile(
          icon: Icons.map_rounded,
          title: tr('Province lab'),
          subtitle: tr('Tap the province, match the capital'),
          onTap: () => context.push('/maplab'),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.timeline_rounded,
          title: tr('Timeline'),
          subtitle: tr('Browse key dates, then put them in order'),
          onTap: () => context.push('/timeline'),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.menu_book_rounded,
          title: tr('Lessons'),
          subtitle: tr('Short reads for each chapter'),
          onTap: () => context.push('/lessons'),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.spellcheck_rounded,
          title: tr('Glossary'),
          subtitle: tr('Key terms in plain words'),
          onTap: () => context.push('/glossary'),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.record_voice_over_rounded,
          title: tr('Oath practice'),
          subtitle: tr('Read it, then recite it with words hidden'),
          onTap: () => context.push('/oath'),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.style_rounded,
          title: tr('Flashcards'),
          subtitle: tr('Flip through key facts by chapter'),
          onTap: () => context.push('/cards'),
        ),
        const SizedBox(height: 10),
        ActionTile(
          icon: Icons.verified_user_outlined,
          title: tr('About and sources'),
          subtitle: tr('Official links and non-affiliation'),
          onTap: () => context.push('/about'),
        ),
      ],
    ),
  );
}
