import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/common.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Explore')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            ActionTile(
              icon: Icons.map_rounded,
              title: 'Province lab',
              subtitle: 'Tap the province, match the capital',
              onTap: () => context.push('/maplab'),
            ),
            const SizedBox(height: 10),
            ActionTile(
              icon: Icons.timeline_rounded,
              title: 'Timeline',
              subtitle: 'Browse key dates, then put them in order',
              onTap: () => context.push('/timeline'),
            ),
            const SizedBox(height: 10),
            ActionTile(
              icon: Icons.record_voice_over_rounded,
              title: 'Oath practice',
              subtitle: 'Read it, then recite it with words hidden',
              onTap: () => context.push('/oath'),
            ),
            const SizedBox(height: 10),
            ActionTile(
              icon: Icons.style_rounded,
              title: 'Flashcards',
              subtitle: 'Flip through key facts by chapter',
              onTap: () => context.push('/cards'),
            ),
            const SizedBox(height: 10),
            ActionTile(
              icon: Icons.verified_user_outlined,
              title: 'About and sources',
              subtitle: 'Official links and non-affiliation',
              onTap: () => context.push('/about'),
            ),
          ],
        ),
      );
}
