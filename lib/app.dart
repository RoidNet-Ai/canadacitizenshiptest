import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/store/stores.dart';
import 'core/theme/app_theme.dart';
import 'features/about/about_page.dart';
import 'features/exam/exam_page.dart';
import 'features/home/home_page.dart';
import 'features/home/shell.dart';
import 'features/maplab/cards_page.dart';
import 'features/maplab/explore_page.dart';
import 'features/maplab/map_lab_page.dart';
import 'features/oath/oath_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/path/path_page.dart';
import 'features/quiz/quiz_page.dart';
import 'features/quiz/results_page.dart';
import 'features/settings/settings_page.dart';
import 'features/stats/stats_page.dart';
import 'features/timeline/timeline_page.dart';

GoRouter buildRouter(bool Function() onboarded) => GoRouter(
      redirect: (context, state) {
        final done = onboarded();
        if (!done && state.matchedLocation != '/welcome') return '/welcome';
        if (done && state.matchedLocation == '/welcome') return '/';
        return null;
      },
      routes: [
        GoRoute(path: '/welcome', builder: (c, s) => const OnboardingPage()),
        StatefulShellRoute.indexedStack(
          builder: (c, s, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/', builder: (c, s) => const HomePage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/path', builder: (c, s) => const PathPage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/explore', builder: (c, s) => const ExplorePage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/progress', builder: (c, s) => const StatsPage()),
            ]),
          ],
        ),
        GoRoute(
            path: '/chapter/:id',
            builder: (c, s) => ChapterPage(chapterId: s.pathParameters['id']!)),
        GoRoute(
            path: '/quiz',
            builder: (c, s) => QuizPage(config: s.extra! as QuizConfig)),
        GoRoute(
            path: '/results',
            builder: (c, s) => ResultsPage(outcome: s.extra! as SessionOutcome)),
        GoRoute(path: '/exam', builder: (c, s) => const ExamPage()),
        GoRoute(path: '/maplab', builder: (c, s) => const MapLabPage()),
        GoRoute(path: '/timeline', builder: (c, s) => const TimelinePage()),
        GoRoute(path: '/oath', builder: (c, s) => const OathPage()),
        GoRoute(path: '/cards', builder: (c, s) => const CardsPage()),
        GoRoute(path: '/settings', builder: (c, s) => const SettingsPage()),
        GoRoute(path: '/about', builder: (c, s) => const AboutPage()),
      ],
    );

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final GoRouter _router =
      buildRouter(() => ref.read(settingsProvider).onboarded);

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    ref.listen(settingsProvider.select((x) => x.onboarded),
        (_, _) => _router.refresh());
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      themeMode: switch (s.themeCode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(s.textScale)),
        child: child!,
      ),
      routerConfig: _router,
    );
  }
}
