import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/engine.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/taper.dart';
import '../../core/update/app_update_service.dart';
import '../learn/learn_page.dart' show lessonCount;
import '../../core/purchases/pro_gate.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateService.instance.checkForUpdates(context);
    });
    if (ref.read(liveClockProvider)) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _greeting(BuildContext context, DateTime now) {
    if (now.hour < 12) return context.tr('goodMorning');
    if (now.hour < 18) return context.tr('goodAfternoon');
    return context.tr('goodEvening');
  }

  Future<void> _slip(BuildContext context) async {
    final ctrl = ref.read(appProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('slipTitle'),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(context.tr('slipBody')),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.tr('slipKeep')),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.tr('slipReset')),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    ctrl.recordSlip(reset: choice);
    messenger.showSnackBar(
      SnackBar(
        content: Text(this.context.tr(choice ? 'slipResetDone' : 'slipLogged')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final now = ref.read(clockProvider)();
    final progress = Progress(app.profile, now);
    final theme = Theme.of(context);
    final days = progress.smokeFree.inDays;
    final tipKey = tipKeys[days % tipKeys.length];
    final reasons = app.profile.reasons;
    final reason = reasons.isEmpty
        ? null
        : reasons[(days + now.day) % reasons.length];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text(
              _greeting(context, now),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              context.tr('homeSubtitle'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            _Hero(progress: progress),
            const SizedBox(height: 16),
            _SosButton(onTap: () => context.push('/craving')),
            const SizedBox(height: 16),
            _StatsGrid(progress: progress, resisted: app.resistedCount),
            const SizedBox(height: 16),
            _NextMilestone(progress: progress),
            const SizedBox(height: 16),
            ProGate(child: _GoalCard(progress: progress)),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/card'),
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(context.tr('shareProgress')),
              ),
            ),
            const SizedBox(height: 16),
            _CheckInCard(),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.school_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(context.tr('learnHomeTitle')),
                subtitle: Text(
                  context.tr('learnHomeSub', {'n': '$lessonCount'}),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/learn'),
              ),
            ),
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.favorite_rounded,
              color: AppColors.danger(context),
              title: context.tr('yourReason'),
              body: reason ?? context.tr('addReasonPrompt'),
              big: reason != null,
            ),
            const SizedBox(height: 12),
            _InfoCard(
              icon: Icons.lightbulb_rounded,
              color: AppColors.warm(context),
              title: context.tr('tipOfDay'),
              body: context.tr(tipKey),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _slip(context),
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: Text(context.tr('iSlipped')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.progress});
  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = progress.smokeFree;
    final days = d.inDays;
    final hms =
        '${two(d.inHours % 24)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.tertiary],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: SizedBox(
          width: 240,
          height: 240,
          child: CustomPaint(
            painter: _RingPainter(
              fraction: progress.nextFraction,
              track: scheme.onPrimary.withValues(alpha: 0.25),
              fill: scheme.onPrimary,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatCount(context, days),
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        vapeFreeDaysLabel(context, days),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onPrimary.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          hms,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.track,
    required this.fill,
  });
  final double fraction;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(arc, 0, math.pi * 2, false, base);
    final top = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = fill;
    canvas.drawArc(arc, -math.pi / 2, math.pi * 2 * fraction, false, top);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.track != track || old.fill != fill;
}

class _SosButton extends StatelessWidget {
  const _SosButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.error,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.sos_rounded,
                  color: theme.colorScheme.onError,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('cravingSos'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                    Text(
                      context.tr('cravingSosSub'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onErrorContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.progress, required this.resisted});
  final Progress progress;
  final int resisted;

  @override
  Widget build(BuildContext context) {
    final p = progress.profile;
    final cells = [
      _StatCell(
        icon: Icons.savings_rounded,
        color: AppColors.money(context),
        label: context.tr('moneySaved'),
        value: formatMoney(context, progress.moneySaved, p.currency),
      ),
      _StatCell(
        icon: Icons.cloud_off_rounded,
        color: Theme.of(context).colorScheme.primary,
        label: context.tr('puffsAvoided'),
        value: formatCount(context, progress.puffsAvoided),
      ),
      _StatCell(
        icon: Icons.science_rounded,
        color: AppColors.warm(context),
        label: context.tr('nicotineAvoided'),
        value: context.tr('mgUnit', {
          'n': formatCount(context, progress.nicotineAvoidedMg),
        }),
      ),
      _StatCell(
        icon: Icons.shield_rounded,
        color: AppColors.danger(context),
        label: context.tr('cravingsResisted'),
        value: formatCount(context, resisted),
      ),
    ];
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cells[0]),
            const SizedBox(width: 12),
            Expanded(child: cells[1]),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: cells[2]),
            const SizedBox(width: 12),
            Expanded(child: cells[3]),
          ],
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextMilestone extends StatelessWidget {
  const _NextMilestone({required this.progress});
  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = progress.next;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: next == null
            ? Row(
                children: [
                  Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.warm(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(context.tr('allMilestonesDone'))),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('nextMilestone'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr(next.key),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        context.tr('inTime', {
                          'time': shortDuration(
                            context,
                            next.after - progress.smokeFree,
                          ),
                        }),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('${next.key}Body'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress.nextFraction,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    this.big = false,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style:
                        (big
                                ? theme.textTheme.titleMedium
                                : theme.textTheme.bodyMedium)
                            ?.copyWith(
                              fontWeight: big ? FontWeight.w800 : null,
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

/// Savings goal: what the money is for, with a progress bar.
class _GoalCard extends ConsumerWidget {
  const _GoalCard({required this.progress});
  final Progress progress;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final p = ref.read(appProvider).profile;
    final name = TextEditingController(text: p.goalName);
    final amount = TextEditingController(
      text: p.goalAmount > 0 ? p.goalAmount.round().toString() : '',
    );
    final ctrl = ref.read(appProvider.notifier);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ctx.tr('goalSetPrompt'),
              style: Theme.of(ctx).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: ctx.tr('goalName')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: ctx.tr('goalAmount')),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final raw = amount.text.trim();
                final parsed = double.tryParse(normalizeNumeric(raw));
                if (raw.isNotEmpty && (parsed == null || parsed < 0)) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(ctx.tr('invalidNumber'))),
                  );
                  return;
                }
                final a = (parsed ?? 0).clamp(0.0, 100000000.0);
                ctrl.updateProfile(
                  ref
                      .read(appProvider)
                      .profile
                      .copyWith(goalName: name.text.trim(), goalAmount: a),
                );
                Navigator.pop(ctx);
              },
              child: Text(ctx.tr('goalSave')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = progress.profile;
    final has = p.goalAmount > 0;
    final saved = progress.moneySaved;
    final ratio = has ? (saved / p.goalAmount).clamp(0.0, 1.0) : 0.0;
    final money = AppColors.money(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _edit(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.flag_rounded, color: money),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      has && p.goalName.isNotEmpty
                          ? p.goalName
                          : context.tr('goalTitle'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (!has)
                Text(
                  context.tr('goalSetPrompt'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 10,
                    color: money,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  ratio >= 1
                      ? context.tr('goalReached')
                      : context.tr('goalProgress', {
                          'saved': formatMoney(context, saved, p.currency),
                          'target': formatMoney(
                            context,
                            p.goalAmount,
                            p.currency,
                          ),
                        }),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One-tap daily check-in: did you stay vape free today?
class _CheckInCard extends ConsumerWidget {
  const _CheckInCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final now = ref.read(clockProvider)();
    final theme = Theme.of(context);
    final answer = app.checkIns[dayKey(now)];
    final streak = checkInStreak(app.checkIns, now);
    final ctrl = ref.read(appProvider.notifier);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.event_available_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('ciTitle'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (streak > 1)
                  Text(
                    checkInStreakLabel(context, streak),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (answer == null) ...[
              Text(context.tr('ciQuestion'), style: theme.textTheme.bodyLarge),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => ctrl.setCheckIn(true),
                      child: Text(context.tr('ciYes')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => ctrl.setCheckIn(false),
                      child: Text(context.tr('ciNo')),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Text(
                context.tr(answer ? 'ciYesMsg' : 'ciNoMsg'),
                style: theme.textTheme.bodyLarge,
              ),
              TextButton(
                onPressed: () => ctrl.setCheckIn(!answer),
                child: Text(context.tr('ciChange')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
