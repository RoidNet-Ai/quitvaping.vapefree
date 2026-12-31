import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/ads/ad_banner.dart';

import 'package:material_ui/material_ui.dart';

import 'core/l10n/strings.dart';
import 'core/engine.dart';
import 'core/purchases/pro.dart';
import 'core/purchases/pro_gate.dart';
import 'core/store/app_store.dart';
import 'core/widget_sync.dart';
import 'core/theme/app_theme.dart';
import 'features/craving/craving_page.dart';
import 'features/health/health_page.dart';
import 'features/home/home_page.dart';
import 'features/journal/journal_page.dart';
import 'features/card/progress_card_page.dart';
import 'features/learn/learn_page.dart';
import 'features/taper/taper_page.dart';
import 'features/paywall/paywall_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/onboarding/profile_editor_page.dart';
import 'features/settings/settings_page.dart';
import 'features/splash/splash_page.dart';
import 'features/stats/stats_page.dart';
import 'features/support/support_page.dart';

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
    GoRoute(
      path: '/paywall',
      builder: (_, st) =>
          PaywallPage(trigger: st.uri.queryParameters['t'] ?? 'settings'),
    ),
    GoRoute(path: '/learn', builder: (_, _) => const LearnPage()),
    GoRoute(path: '/taper', builder: (_, _) => const TaperPage()),
    GoRoute(path: '/card', builder: (_, _) => const ProgressCardPage()),
    GoRoute(path: '/support', builder: (_, _) => const SupportPage()),
    GoRoute(path: '/craving', builder: (_, _) => const CravingPage()),
    GoRoute(path: '/profile', builder: (_, _) => const ProfileEditorPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/home', builder: (_, _) => const HomePage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/health', builder: (_, _) => const HealthPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/journal', builder: (_, _) => const _JournalGate()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/stats', builder: (_, _) => const StatsPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
          ],
        ),
      ],
    ),
  ],
);

class QuitVapingApp extends ConsumerWidget {
  const QuitVapingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    // Keep the home-screen widget in step with the app state.
    ref.listen(appProvider, (_, next) => _syncWidget(ref, next, context));
    final systemLocale = View.of(context).platformDispatcher.locale;
    final effectiveCode = app.localeCode == 'system'
        ? systemLocale.languageCode
        : app.localeCode;
    final locale = app.localeCode == 'system' ? null : Locale(app.localeCode);
    final arabic = effectiveCode == 'ar';
    final mode = switch (app.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    const accent = AppColors.seed;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      onGenerateTitle: (context) => context.tr('appName'),
      locale: locale,
      supportedLocales: [for (final c in Strings.supported) Locale(c)],
      localeResolutionCallback: (l, supported) {
        final code = l?.languageCode;
        return Strings.supported.contains(code)
            ? Locale(code!)
            : const Locale('en');
      },
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeMode: mode,
      theme: appTheme(Brightness.light, accent, arabic: arabic),
      darkTheme: appTheme(Brightness.dark, accent, arabic: arabic),
    );
  }
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _syncWidget(ref, ref.read(appProvider), context),
    );
    // Day-3 streak paywall, once, shortly after the app opens.
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted || !ref.read(lockedProvider)) return;
      final app = ref.read(appProvider);
      final days = Progress(
        app.profile,
        ref.read(clockProvider)(),
      ).smokeFree.inDays;
      if (days >= 3 && !app.paywallShown.containsKey('day3')) {
        context.push('/paywall?t=day3');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return PopScope(
      canPop: shell.currentIndex != 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (shell.currentIndex != 0) {
          shell.goBranch(0);
          return;
        }
        // Double-tap back to exit on the home tab (RoidNet standard).
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(context.tr('pressBackAgain')),
                duration: const Duration(seconds: 2),
              ),
            );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AdBanner(),
            NavigationBar(
              height: 62,
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: context.tr('tabHome'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.favorite_border_rounded),
                  selectedIcon: const Icon(Icons.favorite_rounded),
                  label: context.tr('tabHealth'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.edit_note_outlined),
                  selectedIcon: const Icon(Icons.edit_note_rounded),
                  label: context.tr('tabJournal'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.bar_chart_outlined),
                  selectedIcon: const Icon(Icons.bar_chart_rounded),
                  label: context.tr('tabStats'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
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

/// Journal is a Pro feature: free users see the lock card instead.
class _JournalGate extends ConsumerWidget {
  const _JournalGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(lockedProvider)) return const JournalPage();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('tabJournal'))),
      body: const ProGate(fill: true, child: SizedBox.shrink()),
    );
  }
}

void _syncWidget(WidgetRef ref, AppState app, BuildContext context) {
  final code = app.localeCode == 'system'
      ? View.of(context).platformDispatcher.locale.languageCode
      : app.localeCode;
  ref
      .read(widgetSyncProvider)
      .push(app, Strings.supported.contains(code) ? code : 'en');
}
