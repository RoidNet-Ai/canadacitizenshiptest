import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:in_app_review/in_app_review.dart';

import 'core/ads/ads.dart';
import 'core/ads/att.dart';
import 'core/config/app_config.dart';
import 'core/purchases/purchases.dart';
import 'core/i18n/tr.dart';
import 'core/store/stores.dart';
import 'core/theme/app_theme.dart';
import 'features/about/about_page.dart';
import 'features/exam/exam_page.dart';
import 'features/home/home_page.dart';
import 'widgets/common.dart';
import 'features/home/shell.dart';
import 'features/maplab/cards_page.dart';
import 'core/services/app_update_service.dart';
import 'features/learn/glossary_page.dart';
import 'features/learn/lessons_page.dart';
import 'features/maplab/explore_page.dart';
import 'features/maplab/map_lab_page.dart';
import 'features/oath/oath_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/path/path_page.dart';
import 'features/quiz/quiz_page.dart';
import 'features/pro/paywall_page.dart';
import 'features/pro/results_hooks.dart';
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
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (c, s) =>
                  const UpdateOnLaunch(child: DoubleTapExit(child: HomePage())),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/path', builder: (c, s) => const PathPage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/explore', builder: (c, s) => const ExplorePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/progress', builder: (c, s) => StatsPage())],
        ),
      ],
    ),
    GoRoute(
      path: '/chapter/:id',
      builder: (c, s) => ChapterPage(chapterId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/quiz',
      builder: (c, s) => QuizPage(config: s.extra! as QuizConfig),
    ),
    GoRoute(
      path: '/results',
      builder: (c, s) => ResultsHooks(outcome: s.extra! as SessionOutcome),
    ),
    GoRoute(path: '/exam', builder: (c, s) => ExamPage()),
    GoRoute(path: '/maplab', builder: (c, s) => MapLabPage()),
    GoRoute(path: '/timeline', builder: (c, s) => TimelinePage()),
    GoRoute(path: '/oath', builder: (c, s) => OathPage()),
    GoRoute(path: '/cards', builder: (c, s) => CardsPage()),
    GoRoute(path: '/glossary', builder: (c, s) => const GlossaryPage()),
    GoRoute(path: '/lessons', builder: (c, s) => const LessonsPage()),
    GoRoute(
      path: '/lesson/:id',
      builder: (c, s) => LessonPage(s.pathParameters['id']!),
    ),
    GoRoute(path: '/settings', builder: (c, s) => SettingsPage()),
    GoRoute(path: '/about', builder: (c, s) => AboutPage()),
    GoRoute(
      path: '/pro',
      builder: (c, s) =>
          PaywallPage(source: sourceFrom(s.uri.queryParameters['from'])),
    ),
  ],
);

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(proProvider.notifier).start();
      // ATT prompt must land before any ads SDK work on iOS.
      await requestTrackingPermissionIfNeeded();
      AdService.start(pro: ref.read(proProvider));
      _maybeAskReview();
    });
  }

  /// Smart review prompt: once, on the second app open, three seconds after
  /// the home screen mounts.
  Future<void> _maybeAskReview() async {
    try {
      final prefs = ref.read(prefsProvider);
      final n = (prefs.getInt('open_count') ?? 0) + 1;
      await prefs.setInt('open_count', n);
      if (n != 2) return;
      await Future<void>.delayed(const Duration(seconds: 3));
      final r = InAppReview.instance;
      if (await r.isAvailable()) await r.requestReview();
    } catch (_) {
      // Review prompts are best-effort.
    }
  }

  late final GoRouter _router = buildRouter(
    () => ref.read(settingsProvider).onboarded,
  );

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    // Set before any child builds so every tr() call sees the right language.
    Lang.code = ref.watch(languageProvider);
    ref.listen(proProvider, (_, pro) {
      if (pro) {
        AdService.stop();
      } else {
        AdService.start(pro: false);
      }
    });
    ref.listen(
      settingsProvider.select((x) => x.onboarded),
      (_, _) => _router.refresh(),
    );
    return MaterialApp.router(
      title: AppConfig.appName,
      locale: Locale(Lang.code),
      supportedLocales: [for (final l in Lang.ui) Locale(l.$1)],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      themeMode: switch (s.themeCode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(s.textScale)),
        child: child!,
      ),
      routerConfig: _router,
    );
  }
}
