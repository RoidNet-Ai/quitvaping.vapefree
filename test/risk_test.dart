import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/models/models.dart';
import 'package:quitvaping/core/risk.dart';

CravingLog c(DateTime t) => CravingLog(
  id: '${t.microsecondsSinceEpoch}',
  atMs: t.millisecondsSinceEpoch,
  trigger: 'trgStress',
  intensity: 5,
  resisted: true,
);

void main() {
  final now = DateTime(2026, 11, 27, 12);
  test('too little data gives nothing', () {
    expect(riskHours([c(DateTime(2026, 11, 26, 22))], now), isEmpty);
  });
  test('top hours first, single-log hours ignored, old logs ignored', () {
    final l = [
      for (var d = 1; d <= 4; d++) c(DateTime(2026, 11, 27 - d, 22, 10)),
      for (var d = 1; d <= 2; d++) c(DateTime(2026, 11, 27 - d, 15)),
      c(DateTime(2026, 11, 20, 8)),
      for (var d = 0; d < 5; d++) c(DateTime(2026, 5, 1 + d, 3)),
    ];
    expect(riskHours(l, now), [22, 15]);
  });
}
