import 'models/models.dart';

/// Hours of the day (0-23) when the user's cravings cluster, most frequent
/// first. Uses the last 60 days and needs enough data to mean something.
List<int> riskHours(List<CravingLog> cravings, DateTime now, {int max = 2}) {
  final since = now.subtract(const Duration(days: 60)).millisecondsSinceEpoch;
  final recent = cravings.where((c) => c.atMs >= since).toList();
  if (recent.length < 5) return const [];
  final counts = List<int>.filled(24, 0);
  for (final c in recent) {
    counts[DateTime.fromMillisecondsSinceEpoch(c.atMs).hour]++;
  }
  final hours = [
    for (var h = 0; h < 24; h++)
      if (counts[h] >= 2) h,
  ]..sort((a, b) => counts[b] != counts[a] ? counts[b] - counts[a] : a - b);
  return hours.take(max).toList();
}
