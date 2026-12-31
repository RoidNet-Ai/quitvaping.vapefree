import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/purchases/pro.dart';
import '../../core/purchases/purchase_service.dart';
import '../../core/reminders.dart';
import '../../core/store/app_store.dart';
import '../../core/format.dart';

// Privacy/Terms come from AppConfig (single source, correct utm_source).

/// Full-screen paywall with a visible close button.
/// [trigger] is one of: ob (after onboarding), day3, craving, lock, settings,
/// welcome (the one-time reduced offer shown when the first paywall closes).
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.trigger = 'settings'});
  final String trigger;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  PlanKind _selected = PlanKind.yearly;
  bool _busy = false;
  bool get _welcome => widget.trigger == 'welcome';

  @override
  void initState() {
    super.initState();
    if (const {'ob', 'day3', 'craving', 'welcome'}.contains(widget.trigger)) {
      Future.microtask(
        () => ref.read(appProvider.notifier).markPaywall(widget.trigger),
      );
    }
    // Prefetch the welcome offer so Close never waits on the network.
    if (!_welcome && !ref.read(appProvider).paywallShown.containsKey('welcome')) {
      Future.microtask(() => ref.read(plansProvider(true).future));
    }
  }

  String _money(double v, Plan p) {
    try {
      // Latin digits in every language (owner rule), formatted in one place.
      return formatSimpleCurrency(v, 'en', p.currency);
    } catch (_) {
      return p.priceString;
    }
  }

  Future<void> _close() async {
    final app = ref.read(appProvider);
    // Closing the first paywall (any trigger) immediately shows the
    // one-time discount offer with real discount plans; closing that
    // offer goes back home. If no discount plans load, close normally
    // and offer again next time (welcome is only marked when shown).
    if (!_welcome && !app.paywallShown.containsKey('welcome')) {
      // Close must always respond: cap the welcome wait at 3 seconds.
      final welcome = await ref
          .read(plansProvider(true).future)
          .timeout(const Duration(seconds: 3), onTimeout: () => const <Plan>[]);
      if (!mounted) return;
      if (welcome.isNotEmpty) {
        context.pushReplacement('/paywall?t=welcome');
        return;
      }
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _buy(Plan plan) async {
    setState(() => _busy = true);
    final svc = ref.read(purchaseServiceProvider);
    final outcome = await svc.buy(plan);
    if (!mounted) return;
    setState(() => _busy = false);
    final msg = ScaffoldMessenger.of(context);
    switch (outcome) {
      case PurchaseOutcome.purchased:
        if (plan.kind == PlanKind.removeAds) {
          ref.read(noAdsProvider.notifier).set(true);
        } else {
          ref.read(proProvider.notifier).set(true);
        }
        if (plan.trialDays > 0) {
          final code = ref.read(appProvider).localeCode;
          final reminders = ref.read(reminderServiceProvider);
          // Android 13+: the promised trial reminder needs permission first.
          await reminders.requestPermission();
          if (!mounted) return;
          reminders.scheduleTrialEnd(
                langCode: code == 'system'
                    ? Localizations.localeOf(context).languageCode
                    : code,
                at: ref
                    .read(clockProvider)()
                    .add(Duration(days: plan.trialDays - 1)),
              );
        }
        msg.showSnackBar(SnackBar(content: Text(context.tr('pwThanks'))));
        Navigator.of(context).maybePop();
      case PurchaseOutcome.cancelled:
        break;
      case PurchaseOutcome.failed:
        msg.showSnackBar(SnackBar(content: Text(context.tr('pwFailed'))));
    }
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await ref.read(purchaseServiceProvider).restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) ref.read(proProvider.notifier).set(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr(ok ? 'pwRestored' : 'pwNothingToRestore')),
      ),
    );
    if (ok) Navigator.of(context).maybePop();
  }

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final plansAsync = ref.watch(plansProvider(_welcome));
    final mainPlans = _welcome
        ? ref.watch(plansProvider(false)).value
        : plansAsync.value;
    final plans = [...?plansAsync.value]
      ..sort((a, b) => a.kind.index.compareTo(b.kind.index));
    final title = switch (widget.trigger) {
      'welcome' => 'pwWelcomeTitle',
      'day3' => 'pwTitleDay3',
      'craving' => 'pwTitleCraving',
      _ => 'pwTitle',
    };
    final selected =
        plans.where((p) => p.kind == _selected).firstOrNull ??
        plans.where((p) => p.kind == PlanKind.yearly).firstOrNull ??
        plans.firstOrNull;
    final weekly = (mainPlans ?? plans)
        .where((p) => p.kind == PlanKind.weekly)
        .firstOrNull;

    Widget benefit(IconData i, String k) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(i, color: scheme.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(context.tr(k), style: theme.textTheme.bodyLarge),
          ),
        ],
      ),
    );

    Widget card(Plan p) {
      final on = selected?.kind == p.kind;
      final name = context.tr(switch (p.kind) {
        PlanKind.weekly => 'pwWeekly',
        PlanKind.monthly => 'pwMonthly',
        PlanKind.yearly => 'pwYearly',
        PlanKind.lifetime => 'pwLifetime',
        PlanKind.removeAds => 'pwRemoveAds',
      });
      final price = context.tr(
        switch (p.kind) {
          PlanKind.weekly => 'pwPerWeek',
          PlanKind.monthly => 'pwPerMonth',
          PlanKind.yearly => 'pwPerYear',
          PlanKind.lifetime => 'pwOnce',
          PlanKind.removeAds => 'pwOnce',
        },
        {'price': p.introPriceString ?? p.priceString},
      );
      String? sub;
      String? badge;
      if (p.kind == PlanKind.yearly) {
        final eff = p.introPrice ?? p.price;
        sub = context.tr('pwYearEquiv', {'price': _money(eff / 52, p)});
        if (weekly != null && weekly.price > 0) {
          final pct = ((1 - eff / (weekly.price * 52)) * 100).round();
          if (pct > 0) badge = context.tr('pwSave', {'pct': '$pct'});
        }
        if (_welcome) {
          final main = mainPlans
              ?.where((m) => m.kind == PlanKind.yearly)
              .firstOrNull;
          if (main != null && main.price > eff) {
            final pct = ((1 - eff / main.price) * 100).round();
            badge = context.tr('pwWelcomeOff', {'pct': '$pct'});
          }
        }
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          button: true,
          selected: on,
          label: '$name, $price',
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _selected = p.kind),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: on ? scheme.primary : scheme.outlineVariant,
                  width: on ? 2.5 : 1,
                ),
                color: on
                    ? scheme.primaryContainer.withValues(alpha: 0.45)
                    : null,
              ),
              child: Row(
                children: [
                  Icon(
                    on ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: on ? scheme.primary : scheme.outline,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (p.kind == PlanKind.yearly)
                              _Pill(
                                context.tr('pwPopular'),
                                scheme.primary,
                                scheme.onPrimary,
                              ),
                            if (badge != null)
                              _Pill(
                                badge,
                                scheme.tertiaryContainer,
                                scheme.onTertiaryContainer,
                              ),
                          ],
                        ),
                        Text(price, style: theme.textTheme.bodyMedium),
                        if (sub != null)
                          Text(
                            sub,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final trial = selected != null && selected.trialDays > 0;
    final footLine = selected == null
        ? ''
        : selected.kind == PlanKind.lifetime
        ? context.tr('pwLifetimeLine')
        : selected.kind == PlanKind.removeAds
        ? context.tr('pwRemoveAdsLine')
        : selected.introPrice != null
        ? context.tr('pwWelcomeLine', {
            'first': selected.introPriceString!,
            'price': selected.priceString,
          })
        : trial
        ? context.tr('pwTrialLine', {
            'days': '${selected.trialDays}',
            'price': selected.priceString,
          })
        : context.tr('pwRenewLine');

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
              children: [
                Text(
                  context.tr(title),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr(_welcome ? 'pwWelcomeBody' : 'pwSub'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                benefit(Icons.insights_rounded, 'pwB1'),
                benefit(Icons.savings_outlined, 'pwB2'),
                benefit(Icons.edit_note_rounded, 'pwB3'),
                benefit(Icons.block_rounded, 'pwB4'),
                const SizedBox(height: 18),
                if (plansAsync.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (plans.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      children: [
                        Text(
                          context.tr('pwUnavailable'),
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: () =>
                              ref.invalidate(plansProvider(_welcome)),
                          child: Text(context.tr('retry')),
                        ),
                      ],
                    ),
                  )
                else ...[
                  for (final p in plans) card(p),
                  const SizedBox(height: 6),
                  Text(
                    footLine,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (trial)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        context.tr('pwTrialReminder'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _busy || selected == null
                        ? null
                        : () => _buy(selected),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text(
                            trial
                                ? context.tr('pwCtaTrial', {
                                    'days': '${selected.trialDays}',
                                  })
                                : context.tr('pwCtaBuy'),
                          ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      onPressed: _busy ? null : _restore,
                      child: Text(context.tr('pwRestore')),
                    ),
                    TextButton(
                      onPressed: () => _open(AppConfig.termsOfUseUrl),
                      child: Text(context.tr('pwTerms')),
                    ),
                    TextButton(
                      onPressed: () => _open(AppConfig.privacyPolicyUrl),
                      child: Text(context.tr('pwPrivacy')),
                    ),
                  ],
                ),
              ],
            ),
            PositionedDirectional(
              top: 4,
              start: 4,
              child: IconButton(
                tooltip: context.tr('pwClose'),
                icon: const Icon(Icons.close_rounded),
                onPressed: _close,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.bg, this.fg);
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: fg, fontWeight: FontWeight.w700),
    ),
  );
}
