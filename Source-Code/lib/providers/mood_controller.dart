import 'package:material_ui/material_ui.dart';

import '../data/mood_repository.dart';
import '../models/mood_entry.dart';

/// Holds check-in state and syncs it with the offline repository.
class MoodController extends ChangeNotifier {
  MoodController({MoodRepository? repository})
      : _repository = repository ?? MoodRepository();

  final MoodRepository _repository;
  List<MoodEntry> _entries = <MoodEntry>[];

  List<MoodEntry> get entries => List.unmodifiable(_entries);

  Future<void> load() async {
    _entries = await _repository.loadEntries();
    notifyListeners();
  }
}
