import 'package:material_ui/material_ui.dart';

import '../data/mood_repository.dart';
import '../models/feeling.dart';
import '../models/mood_entry.dart';

/// Holds check-in state and syncs it with the offline repository.
class MoodController extends ChangeNotifier {
  MoodController({MoodRepository? repository})
    : _repository = repository ?? MoodRepository();

  final MoodRepository _repository;
  List<MoodEntry> _entries = <MoodEntry>[];
  bool _loading = true;
  String? _error;

  List<MoodEntry> get entries => List.unmodifiable(_entries);
  bool get loading => _loading;
  String? get error => _error;

  static MoodController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MoodScope>();
    assert(scope != null, 'No MoodScope found in widget tree');
    return scope!.notifier!;
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _entries = await _repository.loadEntries();
    } catch (_) {
      _error = 'Could not read saved check-ins.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<MoodEntry> addEntry(Feeling feeling, {DateTime? at}) async {
    final entry = MoodEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      feeling: feeling,
      createdAt: at ?? DateTime.now(),
    );
    _entries = <MoodEntry>[..._entries, entry];
    notifyListeners();
    await _persist();
    return entry;
  }

  Future<void> markActivityDone(String entryId) async {
    final index = _entries.indexWhere((entry) => entry.id == entryId);
    if (index < 0 || _entries[index].activityCompleted) return;
    final updated = List<MoodEntry>.from(_entries);
    final entry = updated[index];
    updated[index] = MoodEntry(
      id: entry.id,
      feeling: entry.feeling,
      createdAt: entry.createdAt,
      activityCompleted: true,
    );
    _entries = updated;
    notifyListeners();
    await _persist();
  }

  Future<void> clearEntries() async {
    _entries = <MoodEntry>[];
    notifyListeners();
    await _persist();
  }

  /// Explicit demo action from the Parent tab; never auto-seeded.
  Future<void> loadSampleWeek() async {
    final now = DateTime.now();
    final demo = <MoodEntry>[];
    const pattern = <Feeling>[
      Feeling.joy,
      Feeling.joy,
      Feeling.sadness,
      Feeling.fear,
      Feeling.anger,
      Feeling.joy,
      Feeling.joy,
      Feeling.sadness,
      Feeling.joy,
      Feeling.fear,
      Feeling.joy,
    ];
    for (var i = 0; i < pattern.length; i++) {
      final day = now.subtract(Duration(days: i % 6));
      demo.add(
        MoodEntry(
          id: 'sample-$i',
          feeling: pattern[i],
          createdAt: DateTime(day.year, day.month, day.day, 9 + (i % 8), 15),
          activityCompleted: i.isEven,
        ),
      );
    }
    _entries = demo;
    notifyListeners();
    await _persist();
  }

  Future<int?> loadThemeIndex() => _repository.loadThemeIndex();

  Future<void> saveThemeIndex(int index) => _repository.saveThemeIndex(index);

  Future<void> _persist() async {
    try {
      await _repository.saveEntries(_entries);
    } catch (_) {
      _error = 'Could not save check-ins on this device.';
      notifyListeners();
    }
  }
}

/// InheritedNotifier that makes [MoodController] available to all screens.
class MoodScope extends InheritedNotifier<MoodController> {
  const MoodScope({
    super.key,
    required MoodController controller,
    required super.child,
  }) : super(notifier: controller);
}
