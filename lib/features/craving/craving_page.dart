import 'dart:async';

import '../../core/ads/fullscreen_ads.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/review_prompt.dart';
import '../../core/engine.dart';
import '../../core/l10n/strings.dart';
import '../../core/purchases/pro.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';

enum _Stage { setup, active, done }

/// Craving SOS: pick a trigger, then a 5-minute countdown with box
/// breathing, a rotating tip and the user's own reason.
class CravingPage extends ConsumerStatefulWidget {
  const CravingPage({super.key, this.startActive = false});

  /// Opens directly in the countdown stage (used by screenshots and tests).
  final bool startActive;

  @override
  ConsumerState<CravingPage> createState() => _CravingPageState();
}

class _CravingPageState extends ConsumerState<CravingPage>
    with SingleTickerProviderStateMixin {
  static const _total = 300;

  late final AnimationController _breath;
  Timer? _timer;
  _Stage _stage = _Stage.setup;
  String _trigger = 'trgStress';
  double _intensity = 6;
  int _remaining = _total;
  bool? _resisted;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    if (widget.startActive) {
      _stage = _Stage.active;
      _remaining = 214;
      _breath.value = 0.15;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breath.dispose();
    _note.dispose();
    super.dispose();
  }

  void _start() {
    setState(() {
      _stage = _Stage.active;
      _remaining = _total;
    });
    _breath.repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_remaining <= 1) {
        _finishCountdown();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _finishCountdown() {
    _timer?.cancel();
    _breath.stop();
    setState(() {
      _remaining = 0;
      _stage = _Stage.done;
    });
  }

  void _save(bool resisted) {
    ref
        .read(appProvider.notifier)
        .addCraving(
          trigger: _trigger,
          intensity: _intensity.round(),
          resisted: resisted,
          note: _note.text.trim(),
        );
    if (resisted) {
      setState(() => _resisted = true);
      maybeAskForReview();
    } else {
      context.pop();
      FullScreenAds.instance.maybeShowInterstitial();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('sosTitle'))),
      body: SafeArea(
        child: switch (_stage) {
          _Stage.setup => _setup(context),
          _Stage.active => _active(context),
          _Stage.done => _done(context),
        },
      ),
    );
  }

  Widget _setup(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          context.tr('sosIntro'),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          context.tr('sosTriggerQ'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in triggerKeys)
              ChoiceChip(
                label: Text(context.tr(k)),
                selected: _trigger == k,
                onSelected: (_) => setState(() => _trigger = k),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          context.tr('sosIntensityQ'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _intensity,
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: (v) => setState(() => _intensity = v),
              ),
            ),
            SizedBox(
              width: 36,
              child: Text(
                formatCount(context, _intensity.round()),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _start,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(context.tr('sosStart')),
        ),
      ],
    );
  }

  String _phaseKey(double t) => switch ((t * 4).floor().clamp(0, 3)) {
    0 => 'phaseInhale',
    1 => 'phaseHold',
    2 => 'phaseExhale',
    _ => 'phaseHold2',
  };

  /// Circle scale 0..1 for the box breathing position [t] in 0..1.
  double _scale(double t) {
    final phase = (t * 4).floor().clamp(0, 3);
    final local = t * 4 - phase;
    return switch (phase) {
      0 => Curves.easeInOut.transform(local),
      1 => 1.0,
      2 => 1 - Curves.easeInOut.transform(local),
      _ => 0.0,
    };
  }

  Widget _active(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = ref.watch(appProvider);
    final reasons = app.profile.reasons;
    final saved = Progress(app.profile, ref.read(clockProvider)());
    final min = _remaining ~/ 60;
    final sec = _remaining % 60;
    final tip = tipKeys[(_total - _remaining) ~/ 30 % tipKeys.length];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Text(
            context.tr('sosBreathe'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 300,
          child: AnimatedBuilder(
            animation: _breath,
            builder: (context, _) {
              final t = _breath.value;
              final size = 140 + 140 * _scale(t);
              return Center(
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        scheme.primary.withValues(alpha: 0.9),
                        scheme.primary.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    context.tr(_phaseKey(t)),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Column(
            children: [
              Text(
                context.tr('sosRemaining'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '${two(min)}:${two(sec)}',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value: 1 - _remaining / _total,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_rounded, color: AppColors.warm(context)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('sosDistract'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(context.tr(tip), style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (var i = 1; i <= 2; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 20,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.tr(
                              tipKeys[((_total - _remaining) ~/ 30 + i * 4) %
                                  tipKeys.length],
                            ),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (reasons.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.favorite_rounded,
                    color: AppColors.danger(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      reasons[((_total - _remaining) ~/ 20) % reasons.length],
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.savings_rounded,
                      color: AppColors.money(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('sosSaved', {
                          'money': formatMoney(
                            context,
                            saved.moneySaved,
                            app.profile.currency,
                          ),
                        }),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.shield_rounded, color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('sosBeaten', {
                          'n': formatCount(context, app.resistedCount),
                        }),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            context.tr('sosWhy'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => context.push('/support'),
          icon: const Icon(Icons.support_agent_rounded),
          label: Text(context.tr('supportTile')),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _finishCountdown,
          child: Text(context.tr('sosEndEarly')),
        ),
      ],
    );
  }

  Widget _done(BuildContext context) {
    final theme = Theme.of(context);
    if (_resisted == true) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.emoji_events_rounded,
                size: 72,
                color: AppColors.warm(context),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr('sosResistedMsg'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  final app = ref.read(appProvider);
                  final show =
                      ref.read(lockedProvider) &&
                      app.resistedCount >= 1 &&
                      !app.paywallShown.containsKey('craving');
                  context.pop();
                  if (show) {
                    context.push('/paywall?t=craving');
                  } else {
                    FullScreenAds.instance.maybeShowInterstitial();
                  }
                },
                child: Text(context.tr('close')),
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          context.tr('sosCountdownDone'),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr('sosDoneTitle'),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _note,
          maxLines: 3,
          decoration: InputDecoration(hintText: context.tr('noteHint')),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _save(true),
          icon: const Icon(Icons.shield_rounded),
          label: Text(context.tr('sosResisted')),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _save(false),
          child: Text(context.tr('sosVaped')),
        ),
      ],
    );
  }
}
