/// Weekly aggregation computed from local [MoodEntry] data (implemented in M5).
class WeeklySummary {
  const WeeklySummary({this.totalCheckIns = 0});

  final int totalCheckIns;
}
