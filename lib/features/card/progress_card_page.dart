import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/engine.dart';
import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';
import '../../core/utils/format.dart';

/// A shareable image of the user's progress: whole journey or last 30 days.
class ProgressCardPage extends ConsumerStatefulWidget {
  const ProgressCardPage({super.key});

  @override
  ConsumerState<ProgressCardPage> createState() => _ProgressCardPageState();
}

class _ProgressCardPageState extends ConsumerState<ProgressCardPage> {
  final _key = GlobalKey();
  bool _month = false;
  bool _busy = false;

  Future<void> _share(String text) async {
    // iPad needs a source rect for the share sheet.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _busy = true);
    try {
      final boundary =
          _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File(
        '${Directory.systemTemp.path}/quitvaping_progress_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: text,
          sharePositionOrigin: origin,
        ),
      );
    } catch (e) {
      debugPrint('Card share failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final now = ref.read(clockProvider)();
    final progress = Progress(app.profile, now);
    final days = progress.smokeFree.inDays;
    final p = app.profile;

    // Last-30-days numbers: only the part of the streak inside the window.
    final windowDays = days < 30 ? days : 30;
    final since = now.subtract(const Duration(days: 30));
    final resisted30 = app.cravings
        .where((c) => c.resisted && c.at.isAfter(since))
        .length;
    final saved = _month
        ? p.unitsPerWeek * p.costPerUnit * windowDays / 7
        : progress.moneySaved;
    final puffs = _month
        ? (p.unitsPerWeek * windowDays / 7 * p.puffsPerUnit).floor()
        : progress.puffsAvoided;
    final resisted = _month ? resisted30 : app.resistedCount;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('cardTitle'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(context.tr('cardModeTotal')),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(context.tr('cardModeMonth')),
                ),
              ],
              selected: {_month},
              onSelectionChanged: (s) => setState(() => _month = s.first),
            ),
            const SizedBox(height: 16),
            Center(
              child: RepaintBoundary(
                key: _key,
                child: _CardArt(
                  head: context.tr(_month ? 'cardHeadMonth' : 'cardHeadTotal'),
                  big: _month ? '$windowDays' : '$days',
                  stats: [
                    (
                      context.tr('cardSaved'),
                      formatMoney(context, saved, p.currency),
                    ),
                    (context.tr('cardPuffs'), formatCount(context, puffs)),
                    (
                      context.tr('cardResisted'),
                      formatCount(context, resisted),
                    ),
                  ],
                  foot: context.tr('cardFoot', {'name': context.tr('appName')}),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _share(
                      context.tr('cardShareText', {
                        'name': context.tr('appName'),
                        'days': '$days',
                      }),
                    ),
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(context.tr('cardShare')),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card itself: fixed 4:5 ratio, own colours so it looks the same
/// whatever theme or language the app is in.
class _CardArt extends StatelessWidget {
  const _CardArt({
    required this.head,
    required this.big,
    required this.stats,
    required this.foot,
  });

  final String head;
  final String big;
  final List<(String, String)> stats;
  final String foot;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF006B5A), Color(0xFF0B4D55)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              head,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            Expanded(
              child: FittedBox(
                child: Text(
                  big,
                  style: const TextStyle(
                    color: white,
                    fontSize: 120,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            for (final s in stats)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.$1,
                        style: const TextStyle(color: white, fontSize: 14),
                      ),
                    ),
                    Text(
                      s.$2,
                      style: const TextStyle(
                        color: Color(0xFFFFE9A8),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text(
              foot,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: white.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
