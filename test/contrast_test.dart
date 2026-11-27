import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/theme/app_theme.dart';

double _lum(Color c) {
  double f(double v) =>
      v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double ratio(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// WCAG AA audit of theme text/background pairs in light and dark.
void main() {
  for (final b in Brightness.values) {
    final s = appTheme(b, AppColors.seed).colorScheme;
    final surfaces = {
      'surface': s.surface,
      'surfaceContainerLow': s.surfaceContainerLow,
      'surfaceContainerHighest': s.surfaceContainerHighest,
    };
    final fgs = {
      'onSurface': s.onSurface,
      'onSurfaceVariant': s.onSurfaceVariant,
      'primary': s.primary,
      'outline': s.outline,
    };
    for (final sf in surfaces.entries) {
      for (final fg in fgs.entries) {
        test('${b.name} ${fg.key} on ${sf.key} >= 4.5', () {
          expect(ratio(fg.value, sf.value), greaterThanOrEqualTo(4.5));
        });
      }
    }
    for (final sf in surfaces.entries) {
      for (final c in ['money', 'warm', 'danger']) {
        testWidgets('${b.name} $c status color on ${sf.key} >= 4.5', (
          tester,
        ) async {
          late BuildContext ctx;
          await tester.pumpWidget(
            Theme(
              data: appTheme(b, AppColors.seed),
              child: Builder(
                builder: (x) {
                  ctx = x;
                  return const SizedBox();
                },
              ),
            ),
          );
          final col = {
            'money': AppColors.money(ctx),
            'warm': AppColors.warm(ctx),
            'danger': AppColors.danger(ctx),
          }[c]!;
          expect(ratio(col, sf.value), greaterThanOrEqualTo(4.5));
        });
      }
    }
    test('${b.name} onPrimary on primary', () {
      expect(ratio(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
    });
    test('${b.name} onPrimaryContainer', () {
      expect(
        ratio(s.onPrimaryContainer, s.primaryContainer),
        greaterThanOrEqualTo(4.5),
      );
    });
    test('${b.name} onSecondaryContainer', () {
      expect(
        ratio(s.onSecondaryContainer, s.secondaryContainer),
        greaterThanOrEqualTo(4.5),
      );
    });
    test('${b.name} onErrorContainer', () {
      expect(
        ratio(s.onErrorContainer, s.errorContainer),
        greaterThanOrEqualTo(4.5),
      );
    });
    test('${b.name} border (outlineVariant) vs surface >= 3', () {
      expect(ratio(s.outlineVariant, s.surface), greaterThanOrEqualTo(3.0));
    });
  }
}
