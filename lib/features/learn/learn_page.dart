import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_native.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/l10n/strings.dart';
import '../../core/purchases/pro.dart';

/// Number of lessons in the string tables (keys lsn01T/lsn01B ...).
const lessonCount = 31;

/// Lessons up to this index are free; the rest need Pro.
const freeLessons = 11; // 35% of 31 lessons (owner free-tier rule)

/// Guided exercises: key prefix ex1..ex4 and step counts.
const exerciseSteps = [5, 5, 4, 4];

String lessonKey(int i, String part) =>
    'lsn${(i + 1).toString().padLeft(2, '0')}$part';

/// Lessons unlocked for this session by watching a rewarded ad.
class UnlockedLessons extends Notifier<Set<int>> {
  @override
  Set<int> build() => {};
  void add(int i) => state = {...state, i};
}

final unlockedLessonsProvider = NotifierProvider<UnlockedLessons, Set<int>>(
  UnlockedLessons.new,
);

/// True when the current language ships the deeper text for lesson [i].
bool _hasDeep(BuildContext context, int i) {
  final code = Localizations.localeOf(context).languageCode;
  final text = Strings.table[code]?[lessonKey(i, 'X')];
  return text != null && text.isNotEmpty;
}

Future<void> _offerLesson(BuildContext context, WidgetRef ref, int i) async {
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.tr('rewardedLessonTitle')),
      content: Text(ctx.tr('rewardedLessonBody')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(ctx.tr('cancel')),
        ),
        if (FullScreenAds.instance.rewardedReady)
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'ad'),
            child: Text(ctx.tr('rewardedWatch')),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, 'pro'),
          child: Text(ctx.tr('lockCta')),
        ),
      ],
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'pro') {
    context.push('/paywall?t=lock');
    return;
  }
  final earned = await FullScreenAds.instance.showRewarded();
  if (earned) {
    ref.read(unlockedLessonsProvider.notifier).add(i);
  } else if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr('rewardedUnavailable'))));
  }
}

/// When each lesson tile was expanded, so an interstitial shows only after
/// someone actually read it (open for more than 20 seconds).
final _lessonOpenedAt = <int, DateTime>{};

class LearnPage extends ConsumerWidget {
  const LearnPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locked = ref.watch(lockedProvider);
    final unlocked = ref.watch(unlockedLessonsProvider);
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('learnTitle')),
          bottom: TabBar(
            tabs: [
              Tab(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(context.tr('learnTabLessons')),
                ),
              ),
              Tab(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(context.tr('learnTabExercises')),
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                children: [
                  // Rewarded entry is visible before the free lessons run
                  // out, not only after hitting a lock (owner rule).
                  if (locked)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.play_circle_outline_rounded),
                        title: Text(context.tr('rewardedLessonTitle')),
                        subtitle: Text(context.tr('rewardedLessonBody')),
                        trailing: TextButton(
                          onPressed: () {
                            final next = [
                              for (var i = freeLessons; i < lessonCount; i++)
                                if (!unlocked.contains(i)) i,
                            ].firstOrNull;
                            if (next != null) {
                              _offerLesson(context, ref, next);
                            }
                          },
                          child: Text(context.tr('rewardedWatch')),
                        ),
                      ),
                    ),
                  for (var i = 0; i < lessonCount; i++) ...[
                    if (locked && i >= freeLessons && !unlocked.contains(i))
                      ListTile(
                        leading: const Icon(Icons.lock_outline_rounded),
                        title: Text(context.tr(lessonKey(i, 'T'))),
                        subtitle: Text(
                          context.tr('lessonNum', {'n': '${i + 1}'}),
                        ),
                        onTap: () => _offerLesson(context, ref, i),
                      )
                    else
                      ExpansionTile(
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Text(
                          context.tr(lessonKey(i, 'T')),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          16,
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        // Neutral moment for an interstitial: the reader just
                        // finished a lesson and closed it. Fire only after a
                        // real read (>20s open), not on a quick tap-through.
                        onExpansionChanged: (expanded) {
                          if (expanded) {
                            _lessonOpenedAt[i] = DateTime.now();
                            return;
                          }
                          final openedAt = _lessonOpenedAt.remove(i);
                          if (openedAt != null &&
                              DateTime.now().difference(openedAt) >
                                  const Duration(seconds: 20)) {
                            FullScreenAds.instance.maybeShowInterstitial();
                          }
                        },
                        children: [
                          Text(
                            context.tr(lessonKey(i, 'B')),
                            style: theme.textTheme.bodyLarge,
                          ),
                          if (_hasDeep(context, i)) ...[
                            const SizedBox(height: 12),
                            Text(
                              context.tr(lessonKey(i, 'X')),
                              style: theme.textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              context.tr(lessonKey(i, 'S')),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    if (i == 2) const NativeLessonAd(),
                  ],
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      context.tr('learnDisclaimer'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (var j = 0; j < exerciseSteps.length; j++)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          const [
                            Icons.waves_rounded,
                            Icons.visibility_outlined,
                            Icons.water_drop_outlined,
                            Icons.timer_outlined,
                          ][j],
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(
                          context.tr('ex${j + 1}T'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(context.tr('ex${j + 1}I')),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ExercisePage(index: j),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One guided exercise, one step at a time.
class ExercisePage extends StatefulWidget {
  const ExercisePage({super.key, required this.index});
  final int index;

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final n = widget.index + 1;
    final total = exerciseSteps[widget.index];
    final done = _step >= total;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('ex${n}T'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (done ? total : _step + 1) / total,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
              const SizedBox(height: 16),
              Text(
                done
                    ? ''
                    : context.tr('exStep', {
                        'n': '${_step + 1}',
                        'total': '$total',
                      }),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    done
                        ? context.tr('exDoneMsg')
                        : context.tr('ex${n}s${_step + 1}'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              FilledButton(
                onPressed: () => done
                    ? Navigator.of(context).pop()
                    : setState(() => _step++),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(
                  context.tr(
                    done
                        ? 'exDone'
                        : _step == total - 1
                        ? 'exDone'
                        : 'exNext',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
