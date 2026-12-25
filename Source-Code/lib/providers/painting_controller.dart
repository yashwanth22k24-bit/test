import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/emotion.dart';

/// One locally saved freehand artwork, stored as normalized vector strokes
/// so it can be replayed at any screen size without any bundled image assets.
class PaintingEntry {
  const PaintingEntry({
    required this.id,
    required this.createdAt,
    required this.emotion,
    required this.strokes,
  });

  final String id;
  final DateTime createdAt;
  final EmotionId emotion;
  final List<Map<String, dynamic>> strokes;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'emotion': emotion.name,
        'strokes': strokes,
      };

  factory PaintingEntry.fromJson(Map<String, dynamic> json) {
    final parsed = DateTime.tryParse(
      json['createdAt'] is String ? json['createdAt'] as String : '',
    );
    final name = json['emotion'] is String ? json['emotion'] as String : '';
    final matches = EmotionId.values.where((e) => e.name == name).toList();
    final rawStrokes = json['strokes'] is List
        ? (json['strokes'] as List)
            .whereType<Map<String, dynamic>>()
            .toList()
        : <Map<String, dynamic>>[];
    return PaintingEntry(
      id: json['id'] is String && (json['id'] as String).isNotEmpty
          ? json['id'] as String
          : DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: parsed ?? DateTime.now(),
      emotion: matches.isEmpty ? EmotionId.happiness : matches.first,
      strokes: rawStrokes,
    );
  }
}

/// Offline storage for local paintings.
class PaintingRepository {
  static const String paintingsKey = 'colorsense.paintings.v1';
  static const Duration _timeout = Duration(milliseconds: 400);

  Future<SharedPreferences> _prefs() async {
    if (WidgetsBinding.instance.runtimeType.toString() ==
        'AutomatedTestWidgetsFlutterBinding') {
      throw StateError('SharedPreferences is unavailable in widget tests');
    }
    return SharedPreferences.getInstance().timeout(_timeout);
  }

  Future<List<PaintingEntry>> load() async {
    final prefs = await _prefs();
    final raw = prefs.getString(paintingsKey);
    if (raw == null || raw.isEmpty) return <PaintingEntry>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return <PaintingEntry>[];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(PaintingEntry.fromJson)
        .toList();
  }

  Future<void> save(List<PaintingEntry> entries) async {
    final prefs = await _prefs();
    await prefs
        .setString(
          paintingsKey,
          jsonEncode(entries.map((e) => e.toJson()).toList()),
        )
        .timeout(_timeout);
  }
}

/// State for the offline Painting Studio (Prompt 13).
class PaintingController extends ChangeNotifier {
  PaintingController({PaintingRepository? repository})
    : _repository = repository ?? PaintingRepository();

  final PaintingRepository _repository;
  List<PaintingEntry> _entries = <PaintingEntry>[];
  String? _error;

  List<PaintingEntry> get entries => List<PaintingEntry>.unmodifiable(_entries);
  String? get error => _error;

  static PaintingController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PaintingScope>();
    assert(scope != null, 'No PaintingScope found in widget tree');
    return scope!.notifier!;
  }

  Future<void> load() async {
    try {
      _entries = await _repository.load();
      _entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _error = null;
    } catch (_) {
      _error = 'Could not read saved paintings.';
    }
    notifyListeners();
  }

  Future<void> addPainting({
    required EmotionId emotion,
    required List<Map<String, dynamic>> strokes,
  }) async {
    if (strokes.isEmpty) return;
    final entry = PaintingEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      emotion: emotion,
      strokes: strokes,
    );
    _entries = <PaintingEntry>[entry, ..._entries];
    await _persist();
  }

  Future<void> deletePainting(String id) async {
    _entries = _entries.where((entry) => entry.id != id).toList();
    await _persist();
  }

  Future<void> _persist() async {
    notifyListeners();
    try {
      await _repository.save(_entries);
      _error = null;
    } catch (_) {
      _error = 'Could not save painting on this device.';
      notifyListeners();
    }
  }
}

/// InheritedNotifier exposing [PaintingController] to the app.
class PaintingScope extends InheritedNotifier<PaintingController> {
  const PaintingScope({
    super.key,
    required PaintingController controller,
    required super.child,
  }) : super(notifier: controller);
}
