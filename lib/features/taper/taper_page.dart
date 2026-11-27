import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/purchases/pro_gate.dart';
import '../../core/store/app_store.dart';

/// Step-down plan: weekly allowance falls to zero, then the quit timer starts.
class TaperPage extends ConsumerStatefulWidget {
  const TaperPage({super.key});

  @override
  ConsumerState<TaperPage> createState() => _TaperPageState();
}

class _TaperPageState extends ConsumerState<TaperPage> {
  int _weeks = 6;

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final ctrl = ref.read(appProvider.notifier);
    final now = ref.read(clockProvider)();
    final theme = Theme.of(context);
    final plan = app.taper;

    Widget body;
    if (plan == null) {
      final start = app.profile.unitsPerWeek;
      body = ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(context.tr('taperIntro'), style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          Text(
            context.tr('taperStartNote', {'n': start.round().toString()}),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            children: [
              for (final w in const [4, 6, 8])
                ChoiceChip(
                  label: Text(context.tr('taperWeeks', {'n': '$w'})),
                  selected: _weeks == w,
                  onSelected: (_) => setState(() => _weeks = w),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => ctrl.startTaper(_weeks),
            child: Text(context.tr('taperStart')),
          ),
        ],
      );
    } else {
      final finished = plan.isFinished(now);
      final allowance = plan.allowance(now);
      final used = plan.usedThisWeek(now);
      final left = allowance - used;
      body = ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            context.tr('taperWeekOf', {
              'n': '${(plan.weekIndex(now) + 1).clamp(1, plan.weeks)}',
              'total': '${plan.weeks}',
            }),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (finished) ...[
            Text(
              context.tr('taperDone'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                ctrl.quitFromTaper();
                context.pop();
              },
              child: Text(context.tr('taperQuitNow')),
            ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      context.tr('taperAllowance'),
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      '$allowance',
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: allowance == 0
                          ? 1
                          : (used / allowance).clamp(0.0, 1.0),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${context.tr('taperUsed')}: $used',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      left >= 0
                          ? context.tr('taperLeft', {'n': '$left'})
                          : context.tr('taperOver', {'n': '${-left}'}),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: left >= 0
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => ctrl.logTaperUse(1),
                    child: Text(context.tr('taperAdd')),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => ctrl.logTaperUse(-1),
                  child: Text(context.tr('taperUndo')),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          TextButton(
            onPressed: ctrl.endTaper,
            child: Text(context.tr('taperEnd')),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('taperTitle'))),
      body: SafeArea(child: ProGate(fill: true, child: body)),
    );
  }
}
