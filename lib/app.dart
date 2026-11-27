import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/strings.dart';
import 'core/store/app_store.dart';
import 'core/theme/app_theme.dart';
import 'features/craving/craving_page.dart';
import 'features/health/health_page.dart';
import 'features/home/home_page.dart';
import 'features/journal/journal_page.dart';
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
    GoRoute(path: '/support', builder: (_, _) => const SupportPage()),
    GoRoute(path: '/craving', builder: (_, _) => const CravingPage()),
    GoRoute(path: '/profile', builder: (_, _) => const ProfileEditorPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (_, _) => const HomePage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/health', builder: (_, _) => const HealthPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/journal', builder: (_, _) => const JournalPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/stats', builder: (_, _) => const StatsPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
        ]),
      ],
    ),
  ],
);

class QuitVapingApp extends ConsumerWidget {
  const QuitVapingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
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
      routerConfig: _router,
      onGenerateTitle: (context) => context.tr('appName'),
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localeResolutionCallback: (l, supported) {
        if (l != null && l.languageCode == 'ar') return const Locale('ar');
        return const Locale('en');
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
            ..showSnackBar(SnackBar(
              content: Text(context.tr('pressBackAgain')),
              duration: const Duration(seconds: 2),
            ));
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(
            i,
            initialLocation: i == shell.currentIndex,
          ),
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
      ),
    );
  }
}
