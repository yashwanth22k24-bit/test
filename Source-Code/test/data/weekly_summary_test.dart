import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/data/weekly_summary.dart';
import 'package:colorsense/models/feeling.dart';
import 'package:colorsense/models/mood_entry.dart';

void main() {
  test('WeeklySummary counts last 7 days and ignores older entries', () {
    final now = DateTime(2026, 12, 24, 15);
    final entries = [
      MoodEntry(
        id: 'a',
        feeling: Feeling.joy,
        createdAt: now,
        activityCompleted: true,
      ),
      MoodEntry(
        id: 'b',
        feeling: Feeling.joy,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      MoodEntry(
        id: 'c',
        feeling: Feeling.sadness,
        createdAt: now.subtract(const Duration(days: 6)),
        activityCompleted: true,
      ),
      MoodEntry(
        id: 'old',
        feeling: Feeling.anger,
        createdAt: now.subtract(const Duration(days: 9)),
      ),
    ];

    final summary = WeeklySummary.fromEntries(entries, now: now);

    expect(summary.total, 3);
    expect(summary.counts[Feeling.joy], 2);
    expect(summary.counts[Feeling.sadness], 1);
    expect(summary.counts[Feeling.anger], 0);
    expect(summary.dominantFeeling, Feeling.joy);
    expect(summary.activitiesCompleted, 2);
    expect(summary.completionRate, closeTo(2 / 3, 0.001));
    expect(summary.insight, contains('Joy appeared most often'));
    expect(summary.insight, contains('67%'));
  });

  test('WeeklySummary handles an empty week', () {
    final summary = WeeklySummary.fromEntries([], now: DateTime(2026, 12, 24));

    expect(summary.total, 0);
    expect(summary.completionRate, 0);
    expect(summary.dominantFeeling, isNull);
    expect(summary.insight, contains('No check-ins'));
  });
}
