import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import 'pro.dart';

/// Shows [child] for Pro users (and while billing is not configured);
/// otherwise a compact lock card that opens the paywall.
class ProGate extends ConsumerWidget {
  const ProGate({super.key, required this.child, this.fill = false});

  final Widget child;

  /// Centre the lock card in the available space (for whole pages).
  final bool fill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(lockedProvider)) return child;
    final theme = Theme.of(context);
    final card = Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/paywall?t=lock'),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    color: theme.colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('lockTitle'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('lockBody'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // The theme gives FilledButton an infinite minimum width, so it
              // must never sit in a Row next to text.
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: () => context.push('/paywall?t=lock'),
                  child: Text(context.tr('lockCta')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return fill
        ? Center(
            child: Padding(padding: const EdgeInsets.all(20), child: card),
          )
        : card;
  }
}
