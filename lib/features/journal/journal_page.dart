import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';

/// One row of the merged journal timeline.
class _Row {
  const _Row({
    required this.id,
    required this.at,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onDelete,
  });
  final String id;
  final DateTime at;
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onDelete;
}

const _moodIcons = [
  Icons.sentiment_very_dissatisfied_rounded,
  Icons.sentiment_dissatisfied_rounded,
  Icons.sentiment_neutral_rounded,
  Icons.sentiment_satisfied_rounded,
  Icons.sentiment_very_satisfied_rounded,
];

class JournalPage extends ConsumerWidget {
  const JournalPage({super.key});

  Future<void> _addMood(BuildContext context, WidgetRef ref) async {
    var mood = 4;
    final note = TextEditingController();
    final ctrl = ref.read(appProvider.notifier);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('moodQ'),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 1; i <= 5; i++)
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => mood = i),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: mood == i
                                ? Theme.of(context).colorScheme.primaryContainer
                                : null,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Icon(_moodIcons[i - 1], size: 34),
                              Text(
                                context.tr('mood$i'),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: note,
                maxLines: 3,
                decoration: InputDecoration(hintText: context.tr('noteHint')),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  ctrl.addMood(mood, note.text.trim());
                  Navigator.pop(context);
                },
                child: Text(context.tr('save')),
              ),
            ],
          ),
        ),
      ),
    );
    note.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final ctrl = ref.read(appProvider.notifier);
    final theme = Theme.of(context);

    final rows = <_Row>[
      for (final c in app.cravings)
        _Row(
          id: c.id,
          at: c.at,
          icon: c.resisted ? Icons.shield_rounded : Icons.cloud_rounded,
          color: c.resisted
              ? AppColors.money(context)
              : AppColors.warm(context),
          title: context.tr('entryCraving', {'trigger': context.tr(c.trigger)}),
          subtitle: [
            context.tr(c.resisted ? 'entryResisted' : 'entrySlipped'),
            context.tr('intensityLabel', {
              'n': formatCount(context, c.intensity),
            }),
            if (c.note.isNotEmpty) c.note,
          ].join(' · '),
          onDelete: () => ctrl.deleteCraving(c.id),
        ),
      for (final m in app.moods)
        _Row(
          id: m.id,
          at: m.at,
          icon: _moodIcons[(m.mood - 1).clamp(0, 4)],
          color: theme.colorScheme.primary,
          title: context.tr('entryMood', {'mood': context.tr('mood${m.mood}')}),
          subtitle: m.note,
          onDelete: () => ctrl.deleteMood(m.id),
        ),
      for (final s in app.slips)
        _Row(
          id: s.id,
          at: s.at,
          icon: Icons.replay_rounded,
          color: AppColors.danger(context),
          title: context.tr('entrySlip', {
            'time': shortDuration(context, Duration(milliseconds: s.streakMs)),
          }),
          subtitle: '',
          onDelete: () => ctrl.deleteSlip(s.id),
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('journalTitle'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addMood(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(context.tr('logMood')),
      ),
      body: SafeArea(
        child: rows.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        size: 64,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.tr('journalEmpty'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('journalEmptyBody'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                itemCount: rows.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final r = rows[i];
                  return Dismissible(
                    key: ValueKey(r.id),
                    onDismissed: (_) => r.onDelete(),
                    background: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: AlignmentDirectional.centerStart,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: r.color.withValues(alpha: 0.15),
                          child: Icon(r.icon, color: r.color),
                        ),
                        title: Text(
                          r.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          [
                            formatDate(context, r.at, withTime: true),
                            if (r.subtitle.isNotEmpty) r.subtitle,
                          ].join('\n'),
                        ),
                        isThreeLine: r.subtitle.isNotEmpty,
                        // Clear text delete with confirmation naming the
                        // entry (owner rule); swipe alone is not enough.
                        trailing: TextButton(
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(context.tr('deleteEntryQ')),
                                content: Text(r.title),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(context.tr('cancel')),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text(context.tr('delete')),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true) r.onDelete();
                          },
                          child: Text(context.tr('delete')),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
