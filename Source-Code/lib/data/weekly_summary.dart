import '../models/feeling.dart';
import '../models/mood_entry.dart';

/// Aggregated weekly emotional pattern for the Parent tab.
class WeeklySummary {
  const WeeklySummary({
    required this.total,
    required this.counts,
    required this.activitiesCompleted,
    required this.dominantFeeling,
    required this.insight,
    required this.start,
    required this.end,
  });

  final int total;
  final Map<Feeling, int> counts;
  final int activitiesCompleted;
  final Feeling? dominantFeeling;
  final String insight;
  final DateTime start;
  final DateTime end;

  double get completionRate => total == 0 ? 0 : activitiesCompleted / total;

  factory WeeklySummary.fromEntries(List<MoodEntry> entries, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final start = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 6));
    final end = DateTime(today.year, today.month, today.day, 23, 59, 59);
    final week = entries.where(
      (entry) =>
          !entry.createdAt.isBefore(start) && !entry.createdAt.isAfter(end),
    );

    final counts = <Feeling, int>{
      for (final feeling in Feeling.values) feeling: 0,
    };
    var completed = 0;
    var total = 0;
    for (final entry in week) {
      counts[entry.feeling] = (counts[entry.feeling] ?? 0) + 1;
      if (entry.activityCompleted) completed++;
      total++;
    }

    Feeling? dominant;
    var max = 0;
    for (final feeling in Feeling.values) {
      final count = counts[feeling] ?? 0;
      if (count > max) {
        max = count;
        dominant = feeling;
      }
    }

    final insight = total == 0
        ? 'No check-ins in the last 7 days. A small daily colour check-in can start a gentle conversation.'
        : dominant == null
        ? 'Keep exploring colours together this week.'
        : '${dominant.label} appeared most often ($max of $total check-ins). '
              '${((completed / total) * 100).round()}% of check-ins were followed by a calm activity.';

    return WeeklySummary(
      total: total,
      counts: counts,
      activitiesCompleted: completed,
      dominantFeeling: dominant,
      insight: insight,
      start: start,
      end: end,
    );
  }
}
