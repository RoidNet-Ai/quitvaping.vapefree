import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/models/taper.dart';
import 'package:quitvaping/core/store/app_store.dart';

void main() {
  final start = DateTime(2026, 11, 1, 9);
  final plan = TaperPlan(
    startMs: start.millisecondsSinceEpoch,
    weeks: 4,
    startPerWeek: 8,
  );

  test('allowance falls in equal steps to zero', () {
    int a(int day) => plan.allowance(start.add(Duration(days: day)));
    expect([a(0), a(6), a(7), a(14), a(21)], [8, 8, 6, 4, 2]);
    expect(a(28), 0);
    expect(plan.isFinished(start.add(const Duration(days: 28))), true);
    expect(plan.isFinished(start.add(const Duration(days: 27))), false);
  });

  test('uses are counted per plan week and survive JSON', () {
    var p = plan
        .withUse(start, 1)
        .withUse(start.add(const Duration(days: 2)), 2);
    p = p.withUse(start.add(const Duration(days: 8)), 1);
    expect(p.usedThisWeek(start.add(const Duration(days: 3))), 3);
    expect(p.usedThisWeek(start.add(const Duration(days: 9))), 1);
    expect(p.withUse(start, -5).uses[dayKey(start)], 0);
    final q = AppState.fromJson(AppState(taper: p).toJson()).taper!;
    expect(q.uses, p.uses);
    expect(q.weeks, 4);
  });

  test('check-in streak counts back from today or yesterday', () {
    final now = DateTime(2026, 11, 10, 20);
    final c = {
      dayKey(now.subtract(const Duration(days: 1))): true,
      dayKey(now.subtract(const Duration(days: 2))): true,
      dayKey(now.subtract(const Duration(days: 4))): true,
    };
    expect(checkInStreak(c, now), 2);
    expect(checkInStreak({...c, dayKey(now): true}, now), 3);
    expect(checkInStreak({...c, dayKey(now): false}, now), 0);
    final back = AppState.fromJson(AppState(checkIns: c).toJson());
    expect(back.checkIns, c);
  });
}
