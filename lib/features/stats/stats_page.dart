import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/engine.dart';
import '../../core/l10n/strings.dart';
import '../../core/purchases/pro_gate.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';

class _Badge {
  const _Badge(this.key, this.icon, this.earned);
  final String key;
  final IconData icon;
  final bool earned;
}

List<_Badge> _badges(AppState app, Progress p) {
  final best = p.bestStreak;
  return [
    _Badge(
      'achFirstDay',
      Icons.wb_sunny_rounded,
      best >= const Duration(days: 1),
    ),
    _Badge(
      'achThreeDays',
      Icons.local_fire_department_rounded,
      best >= const Duration(days: 3),
    ),
    _Badge(
      'achWeek',
      Icons.calendar_view_week_rounded,
      best >= const Duration(days: 7),
    ),
    _Badge(
      'achMonth',
      Icons.calendar_month_rounded,
      best >= const Duration(days: 30),
    ),
    _Badge(
      'achYear',
      Icons.workspace_premium_rounded,
      best >= const Duration(days: 365),
    ),
    _Badge('achResisted10', Icons.shield_rounded, app.resistedCount >= 10),
    _Badge('achResisted50', Icons.security_rounded, app.resistedCount >= 50),
    _Badge('achMoney100', Icons.savings_rounded, p.moneySaved >= 100),
    _Badge(
      'achReasons',
      Icons.favorite_rounded,
      app.profile.reasons.isNotEmpty,
    ),
    _Badge('achJournal', Icons.edit_note_rounded, app.moods.length >= 5),
  ];
}

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final now = ref.read(clockProvider)();
    final progress = Progress(app.profile, now);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Cravings per day for the last 7 days (index 6 = today).
    final today = DateTime(now.year, now.month, now.day);
    final resisted = List<int>.filled(7, 0);
    final slipped = List<int>.filled(7, 0);
    for (final c in app.cravings) {
      final day = DateTime(c.at.year, c.at.month, c.at.day);
      final diff = today.difference(day).inDays;
      if (diff < 0 || diff > 6) continue;
      (c.resisted ? resisted : slipped)[6 - diff]++;
    }
    final maxDay = [
      for (var i = 0; i < 7; i++) resisted[i] + slipped[i],
      1,
    ].reduce((a, b) => a > b ? a : b);

    final triggers = <String, int>{};
    for (final c in app.cravings) {
      triggers[c.trigger] = (triggers[c.trigger] ?? 0) + 1;
    }
    final topTriggers = triggers.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final badges = _badges(app, progress);

    Widget section(String key) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        context.tr(key),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    Widget pill(String label, String value, Color color) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('statsTitle'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                pill(
                  context.tr('bestStreak'),
                  progress.bestStreak == Duration.zero
                      ? formatCount(context, 0)
                      : shortDuration(context, progress.bestStreak),
                  scheme.primary,
                ),
                const SizedBox(width: 8),
                pill(
                  context.tr('totalResisted'),
                  formatCount(context, app.resistedCount),
                  AppColors.money(context),
                ),
                const SizedBox(width: 8),
                pill(
                  context.tr('totalSlips'),
                  formatCount(context, app.slips.length),
                  AppColors.danger(context),
                ),
              ],
            ),
            section('last7Days'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    SizedBox(
                      height: 130,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (slipped[i] > 0)
                                    Container(
                                      width: 18,
                                      height: 110 * slipped[i] / maxDay,
                                      decoration: BoxDecoration(
                                        color: AppColors.warm(context),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  if (resisted[i] > 0)
                                    Container(
                                      width: 18,
                                      margin: const EdgeInsets.only(top: 2),
                                      height: 110 * resisted[i] / maxDay,
                                      decoration: BoxDecoration(
                                        color: AppColors.money(context),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  if (resisted[i] + slipped[i] == 0)
                                    Container(
                                      width: 18,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: scheme.outlineVariant,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: Text(
                              formatCount(
                                context,
                                today.subtract(Duration(days: 6 - i)).day,
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 10,
                          color: AppColors.money(context),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          context.tr('legendResisted'),
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.circle,
                          size: 10,
                          color: AppColors.warm(context),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          context.tr('legendSlipped'),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            section('topTriggers'),
            ProGate(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: topTriggers.isEmpty
                      ? Text(
                          context.tr('noTriggersYet'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        )
                      : Column(
                          children: [
                            for (final e in topTriggers.take(5))
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 120,
                                      child: Text(
                                        context.tr(e.key),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Expanded(
                                      child: LinearProgressIndicator(
                                        value:
                                            e.value / topTriggers.first.value,
                                        minHeight: 8,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 32,
                                      child: Text(
                                        formatCount(context, e.value),
                                        textAlign: TextAlign.end,
                                        style: theme.textTheme.labelLarge,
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
            section('achievements'),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
              children: [
                for (final b in badges)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Opacity(
                        opacity: b.earned ? 1 : 0.4,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              b.icon,
                              size: 32,
                              color: b.earned
                                  ? AppColors.warm(context)
                                  : scheme.outline,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              context.tr(b.key),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
