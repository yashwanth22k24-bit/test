import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/emotion.dart';
import '../models/journal_entry.dart';

/// Offline storage for private journal entries.
class JournalRepository {
  static const String journalKey = 'colorsense.journal.v1';
  static const Duration _timeout = Duration(milliseconds: 400);

  Future<SharedPreferences> _prefs() async {
    if (WidgetsBinding.instance.runtimeType.toString() ==
        'AutomatedTestWidgetsFlutterBinding') {
      throw StateError('SharedPreferences is unavailable in widget tests');
    }
    return SharedPreferences.getInstance().timeout(_timeout);
  }

  Future<List<JournalEntry>> load() async {
    final prefs = await _prefs();
    final raw = prefs.getString(journalKey);
    if (raw == null || raw.isEmpty) return <JournalEntry>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return <JournalEntry>[];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(JournalEntry.fromJson)
        .toList();
  }

  Future<void> save(List<JournalEntry> entries) async {
    final prefs = await _prefs();
    final encoded = jsonEncode(
      entries.map((entry) => entry.toJson()).toList(),
    );
    await prefs.setString(journalKey, encoded).timeout(_timeout);
  }
}

/// Child-friendly journal state: newest entries first (Prompt 15).
class JournalController extends ChangeNotifier {
  JournalController({JournalRepository? repository})
    : _repository = repository ?? JournalRepository();

  final JournalRepository _repository;
  List<JournalEntry> _entries = <JournalEntry>[];
  String? _error;

  List<JournalEntry> get entries => List<JournalEntry>.unmodifiable(_entries);
  String? get error => _error;

  static JournalController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<JournalScope>();
    assert(scope != null, 'No JournalScope found in widget tree');
    return scope!.notifier!;
  }

  Future<void> load() async {
    try {
      _entries = await _repository.load();
      _entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _error = null;
    } catch (_) {
      _error = 'Could not read saved journal entries.';
    }
    notifyListeners();
  }

  Future<void> addEntry({
    required EmotionId emotion,
    required String prompt,
    required String note,
  }) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) return;
    final entry = JournalEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      emotion: emotion,
      prompt: prompt,
      note: trimmed,
    );
    _entries = <JournalEntry>[entry, ..._entries];
    await _persist();
  }

  Future<void> deleteEntry(String id) async {
    _entries = _entries.where((entry) => entry.id != id).toList();
    await _persist();
  }

  Future<void> _persist() async {
    notifyListeners();
    try {
      await _repository.save(_entries);
      _error = null;
    } catch (_) {
      _error = 'Could not save journal on this device.';
      notifyListeners();
    }
  }
}

/// InheritedNotifier exposing [JournalController] to the app.
class JournalScope extends InheritedNotifier<JournalController> {
  const JournalScope({
    super.key,
    required JournalController controller,
    required super.child,
  }) : super(notifier: controller);
}
