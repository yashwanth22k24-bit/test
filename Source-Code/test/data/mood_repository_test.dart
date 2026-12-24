import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/data/mood_repository.dart';
import 'package:colorsense/models/feeling.dart';
import 'package:colorsense/models/mood_entry.dart';
import 'package:colorsense/providers/mood_controller.dart';

class InMemoryMoodRepository extends MoodRepository {
  List<MoodEntry> stored = <MoodEntry>[];

  @override
  Future<List<MoodEntry>> loadEntries() async => List.unmodifiable(stored);

  @override
  Future<void> saveEntries(List<MoodEntry> entries) async {
    stored = List.unmodifiable(entries);
  }
}

void main() {
  test('MoodEntry JSON round-trip preserves feeling and flags', () {
    final entry = MoodEntry(
      id: 'e1',
      feeling: Feeling.fear,
      createdAt: DateTime(2026, 12, 24, 9, 30),
      activityCompleted: true,
    );

    final decoded = MoodEntry.fromJson(entry.toJson());

    expect(decoded.id, 'e1');
    expect(decoded.feeling, Feeling.fear);
    expect(decoded.createdAt, DateTime(2026, 12, 24, 9, 30));
    expect(decoded.activityCompleted, isTrue);
  });

  test(
    'MoodController persists check-ins offline and marks activity done',
    () async {
      final repository = InMemoryMoodRepository();
      final controller = MoodController(repository: repository);
      await controller.load();
      expect(controller.entries, isEmpty);

      final entry = await controller.addEntry(Feeling.joy);
      expect(controller.entries, hasLength(1));
      expect(repository.stored.single.feeling, Feeling.joy);

      await controller.markActivityDone(entry.id);
      expect(controller.entries.single.activityCompleted, isTrue);
      expect(repository.stored.single.activityCompleted, isTrue);

      await controller.clearEntries();
      expect(controller.entries, isEmpty);
      expect(repository.stored, isEmpty);
    },
  );
}
