import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/models.dart';
import '../../core/store/app_store.dart';
import 'profile_sections.dart';

/// Four-step setup: welcome, habit, quit time, reasons.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  static const _steps = 4;
  int _step = 0;
  late Profile _draft;
  late final DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = ref.read(clockProvider)();
    _draft = ref.read(appProvider).profile.copyWith(
          quitAtMs: _now.millisecondsSinceEpoch,
        );
  }

  void _finish() {
    ref.read(appProvider.notifier).completeOnboarding(_draft);
    context.go('/home');
  }

  Widget _welcome(BuildContext context) {
    final theme = Theme.of(context);
    Widget benefit(IconData icon, String key) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(context.tr(key),
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Icon(Icons.air_rounded,
                size: 52, color: theme.colorScheme.onPrimary),
          ),
        ),
        const SizedBox(height: 24),
        Text(context.tr('obWelcomeTitle'),
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Text(context.tr('obWelcomeBody'),
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 20),
        benefit(Icons.timer_outlined, 'obBenefit1'),
        benefit(Icons.savings_outlined, 'obBenefit2'),
        benefit(Icons.sos_rounded, 'obBenefit3'),
        benefit(Icons.favorite_border_rounded, 'obBenefit4'),
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(Icons.lock_outline_rounded,
                size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(context.tr('obPrivacy'),
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stepBody(BuildContext context) {
    final theme = Theme.of(context);
    Widget titled(String title, String body, Widget child) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr(title),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(context.tr(body),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 24),
            child,
          ],
        );
    return switch (_step) {
      0 => _welcome(context),
      1 => titled(
          'obHabitTitle',
          'obHabitBody',
          HabitSection(
              value: _draft, onChanged: (p) => setState(() => _draft = p))),
      2 => titled(
          'obQuitTitle',
          'obQuitBody',
          QuitTimeSection(
              value: _draft,
              now: _now,
              onChanged: (p) => setState(() => _draft = p))),
      _ => titled(
          'obReasonsTitle',
          'obReasonsBody',
          ReasonsSection(
              value: _draft, onChanged: (p) => setState(() => _draft = p))),
    };
  }

  @override
  Widget build(BuildContext context) {
    final last = _step == _steps - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: LinearProgressIndicator(
                value: (_step + 1) / _steps,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: KeyedSubtree(
                      key: ValueKey(_step), child: _stepBody(context)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: Text(context.tr('back')),
                    ),
                  const Spacer(),
                  SizedBox(
                    width: 200,
                    child: FilledButton(
                      onPressed:
                          last ? _finish : () => setState(() => _step++),
                      child: Text(context.tr(last ? 'start' : 'next')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
