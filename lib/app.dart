import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/ads/ads_init.dart';
import 'core/ads/banner_ad_bar.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/billing/billing.dart';
import 'core/data/lessons.dart';
import 'core/l10n/strings.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/about/disclaimer_page.dart';
import 'features/diary/diary_page.dart';
import 'features/home/home_page.dart';
import 'features/lesson/lesson_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/progress/progress_page.dart';
import 'features/paywall/paywall_page.dart';
import 'features/program/facts_page.dart';
import 'features/program/program_page.dart';
import 'features/review/review_page.dart';
import 'features/settings/settings_page.dart';
import 'features/awake/awake_page.dart';
import 'features/tools/caffeine_page.dart';
import 'features/tools/thoughts_page.dart';
import 'features/tools/sleep_visit_page.dart';

final _router = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/home', builder: (_, _) => const HomePage())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/diary', builder: (_, _) => const DiaryPage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/program', builder: (_, _) => const ProgramPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
          ],
        ),
      ],
    ),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
    GoRoute(path: '/disclaimer', builder: (_, _) => const DisclaimerPage()),
    // extra: true opens the discount offer (see PaywallPage); anything
    // else opens the first paywall.
    GoRoute(
      path: '/paywall',
      builder: (_, state) => PaywallPage(discount: state.extra == true),
    ),
    GoRoute(path: '/progress', builder: (_, _) => const ProgressPage()),
    GoRoute(path: '/review', builder: (_, _) => const ReviewPage()),
    GoRoute(path: '/facts', builder: (_, _) => const FactsPage()),
    GoRoute(path: '/awake', builder: (_, _) => const AwakePage()),
    GoRoute(path: '/sleep-visit', builder: (_, _) => const SleepVisitPage()),
    GoRoute(path: '/caffeine', builder: (_, _) => const CaffeinePage()),
    GoRoute(path: '/thoughts', builder: (_, _) => const ThoughtsPage()),
    // A lesson can be addressed by extra (in-app) or ?n= (deep link).
    // Out-of-range numbers go to the programme instead of a wrong lesson;
    // the paid gate itself is enforced inside LessonPage.
    GoRoute(
      path: '/lesson',
      redirect: (_, state) {
        final n = state.extra is int
            ? state.extra as int
            : int.tryParse(state.uri.queryParameters['n'] ?? '');
        if (n == null || n < 1 || n > lessonCount) return '/program';
        return null;
      },
      builder: (_, state) => LessonPage(
        index: state.extra is int
            ? state.extra as int
            : int.parse(state.uri.queryParameters['n']!),
      ),
    ),
  ],
);

class SleepResetApp extends ConsumerWidget {
  const SleepResetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sleepProvider);
    final billing = ref.watch(billingProvider); // starts billing
    AdsInit.pro = billing.pro; // pro removes every ad
    final systemLang =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final lang = state.localeCode == 'system' ? systemLang : state.localeCode;
    final arabic = lang == 'ar';
    final mode = switch (state.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (ctx) => ctx.tr('appName'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light, arabic: arabic),
      darkTheme: AppTheme.build(Brightness.dark, arabic: arabic),
      themeMode: mode,
      locale: state.localeCode == 'system' ? null : Locale(state.localeCode),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        final surface = Theme.of(context).scaffoldBackgroundColor;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: surface,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: surface,
            systemNavigationBarIconBrightness:
                dark ? Brightness.light : Brightness.dark,
          ),
          child: _FirstRunGate(child: child!),
        );
      },
    );
  }
}

/// Routes a first-time user through onboarding and the health note once.
class _FirstRunGate extends ConsumerStatefulWidget {
  const _FirstRunGate({required this.child});
  final Widget child;

  @override
  ConsumerState<_FirstRunGate> createState() => _FirstRunGateState();
}

class _FirstRunGateState extends ConsumerState<_FirstRunGate>
    with WidgetsBindingObserver {
  DateTime? _backgroundAt;
  bool _adsStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _backgroundAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final since = _backgroundAt;
      _backgroundAt = null;
      final progress = ref.read(sleepProvider);
      final pastFirstRun =
          progress.onboarded && progress.disclaimerAccepted;
      final loc = _router.routeInformationProvider.value.uri.path;
      final blocked =
          const {'/onboarding', '/disclaimer', '/paywall', '/lesson'}
              .contains(loc);
      if (since != null && pastFirstRun && !blocked) {
        FullscreenAds.maybeShowAppOpen(DateTime.now().difference(since));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(sleepProvider);
    final pro = ref.watch(billingProvider).pro;
    // Consent/ATT/ads start only after onboarding and the health note, so
    // no system prompt covers the first run, and never for Pro users.
    if (!_adsStarted &&
        progress.onboarded &&
        progress.disclaimerAccepted &&
        !pro) {
      _adsStarted = true;
      AdsInit.start().then((_) {
        if (AdsInit.adsReady.value) FullscreenAds.preload();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loc = _router.routeInformationProvider.value.uri.path;
      if (!progress.onboarded) {
        if (loc != '/onboarding') _router.go('/onboarding');
      } else if (!progress.disclaimerAccepted) {
        if (loc != '/disclaimer') _router.go('/disclaimer');
      }
    });
    return widget.child;
  }
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  DateTime? _lastBack;
  StatefulNavigationShell get shell => widget.shell;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (shell.currentIndex != 0) {
          shell.goBranch(0);
          return;
        }
        final now = DateTime.now();
        if (_lastBack != null &&
            now.difference(_lastBack!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
          return;
        }
        _lastBack = now;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(context.tr('pressBackAgain')),
          ),
        );
      },
      child: Scaffold(
        body: shell,
        // Banner ABOVE the bottom navigation bar (owner rule 2026-12-15).
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!ref.watch(billingProvider).pro) const BannerAdBar(),
            NavigationBar(
              // Slim bottom bar (owner rule 2026-12-15): ~60dp, banner
              // fully above it.
              height: 60,
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.bedtime_outlined),
                  selectedIcon: const Icon(Icons.bedtime),
                  label: context.tr('tabTonight'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.event_note_outlined),
                  selectedIcon: const Icon(Icons.event_note),
                  label: context.tr('tabDiary'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book),
                  label: context.tr('tabProgram'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: context.tr('tabSettings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
