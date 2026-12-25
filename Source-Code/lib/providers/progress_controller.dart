import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/reward.dart';

/// Offline storage for stars, completed activities and Color Buddy customization.
class ProgressRepository {
  static const String progressKey = 'colorsense.progress.v1';
  static const Duration _timeout = Duration(milliseconds: 400);

  Future<SharedPreferences> _prefs() async {
    if (WidgetsBinding.instance.runtimeType.toString() ==
        'AutomatedTestWidgetsFlutterBinding') {
      // Widget tests inject fake controllers/repositories; avoid leaving
      // pending platform-channel calls or timeout timers behind.
      throw StateError('SharedPreferences is unavailable in widget tests');
    }
    return SharedPreferences.getInstance().timeout(_timeout);
  }

  Future<Map<String, dynamic>> load() async {
    final prefs = await _prefs();
    final raw = prefs.getString(progressKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return <String, dynamic>{};
    return decoded;
  }

  Future<void> save(Map<String, dynamic> data) async {
    final prefs = await _prefs();
    await prefs.setString(progressKey, jsonEncode(data)).timeout(_timeout);
  }
}

/// Immutable snapshot of locally earned progress.
class ProgressSnapshot {
  const ProgressSnapshot({
    this.stars = 0,
    this.completedStories = const <String>[],
    this.completedGames = const <String>[],
    this.completedQuizzes = const <String>[],
    this.calmCompletions = 0,
    this.journalEntries = 0,
    this.paintingCount = 0,
    this.accessory = BuddyAccessory.none,
    this.buddyColorIndex = 0,
    this.backgroundIndex = 0,
  });

  final int stars;
  final List<String> completedStories;
  final List<String> completedGames;
  final List<String> completedQuizzes;
  final int calmCompletions;
  final int journalEntries;
  final int paintingCount;
  final BuddyAccessory accessory;
  final int buddyColorIndex;
  final int backgroundIndex;

  Map<String, int> get counts => <String, int>{
        'stories': completedStories.length,
        'games': completedGames.length + completedQuizzes.length,
        'checkins': 0, // supplied by MoodController at display time
        'calm': calmCompletions,
        'journal': journalEntries,
        'painting': paintingCount,
      };

  List<AchievementBadge> earnedBadges({int checkIns = 0}) {
    final withCheckIns = <String, int>{...counts, 'checkins': checkIns};
    return kAchievementBadges
        .where((badge) => badge.isEarned(withCheckIns))
        .toList();
  }

  bool isAccessoryUnlocked(BuddyAccessory item) =>
      stars >= item.starsRequired;
}

/// Child-friendly, purely positive reward state (Prompt 17).
class ProgressController extends ChangeNotifier {
  ProgressController({ProgressRepository? repository})
    : _repository = repository ?? ProgressRepository();

  final ProgressRepository _repository;
  ProgressSnapshot _snapshot = const ProgressSnapshot();
  String? _error;

  ProgressSnapshot get snapshot => _snapshot;
  String? get error => _error;

  static ProgressController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProgressScope>();
    assert(scope != null, 'No ProgressScope found in widget tree');
    return scope!.notifier!;
  }

  Future<void> load() async {
    try {
      final raw = await _repository.load();
      final accessoryIndex = raw['accessory'] is int
          ? raw['accessory'] as int
          : BuddyAccessory.none.index;
      final safeAccessory = accessoryIndex >= 0 &&
              accessoryIndex < BuddyAccessory.values.length
          ? BuddyAccessory.values[accessoryIndex]
          : BuddyAccessory.none;
      _snapshot = ProgressSnapshot(
        stars: _asInt(raw['stars']),
        completedStories: _asStringList(raw['completedStories']),
        completedGames: _asStringList(raw['completedGames']),
        completedQuizzes: _asStringList(raw['completedQuizzes']),
        calmCompletions: _asInt(raw['calmCompletions']),
        journalEntries: _asInt(raw['journalEntries']),
        paintingCount: _asInt(raw['paintingCount']),
        accessory: safeAccessory,
        buddyColorIndex: _asInt(raw['buddyColorIndex']),
        backgroundIndex: _asInt(raw['backgroundIndex']),
      );
      _error = null;
    } catch (_) {
      _error = 'Could not read saved progress.';
    }
    notifyListeners();
  }

  /// Awards stars and records a completed story once.
  Future<void> completeStory(String id, {int stars = 2}) async {
    if (_snapshot.completedStories.contains(id)) return;
    _snapshot = ProgressSnapshot(
      stars: _snapshot.stars + stars,
      completedStories: <String>[..._snapshot.completedStories, id],
      completedGames: _snapshot.completedGames,
      completedQuizzes: _snapshot.completedQuizzes,
      calmCompletions: _snapshot.calmCompletions,
      journalEntries: _snapshot.journalEntries,
      paintingCount: _snapshot.paintingCount,
      accessory: _snapshot.accessory,
      buddyColorIndex: _snapshot.buddyColorIndex,
      backgroundIndex: _snapshot.backgroundIndex,
    );
    await _persist();
  }

  Future<void> completeGame(String id, {int stars = 2}) async {
    if (_snapshot.completedGames.contains(id)) return;
    _snapshot = _copy(
      stars: _snapshot.stars + stars,
      completedGames: <String>[..._snapshot.completedGames, id],
    );
    await _persist();
  }

  Future<void> completeQuiz(String id, {int stars = 2}) async {
    if (_snapshot.completedQuizzes.contains(id)) return;
    _snapshot = _copy(
      stars: _snapshot.stars + stars,
      completedQuizzes: <String>[..._snapshot.completedQuizzes, id],
    );
    await _persist();
  }

  Future<void> recordCalmCompletion() async {
    _snapshot = _copy(
      stars: _snapshot.stars + 1,
      calmCompletions: _snapshot.calmCompletions + 1,
    );
    await _persist();
  }

  Future<void> recordJournalEntry() async {
    _snapshot = _copy(
      stars: _snapshot.stars + 1,
      journalEntries: _snapshot.journalEntries + 1,
    );
    await _persist();
  }

  Future<void> recordPainting() async {
    _snapshot = _copy(paintingCount: _snapshot.paintingCount + 1);
    await _persist();
  }

  Future<void> selectAccessory(BuddyAccessory accessory) async {
    if (!_snapshot.isAccessoryUnlocked(accessory)) return;
    _snapshot = _copy(accessory: accessory);
    await _persist();
  }

  Future<void> setBuddyColor(int index) async {
    _snapshot = _copy(buddyColorIndex: index);
    await _persist();
  }

  Future<void> setBackground(int index) async {
    _snapshot = _copy(backgroundIndex: index);
    await _persist();
  }

  ProgressSnapshot _copy({
    int? stars,
    List<String>? completedStories,
    List<String>? completedGames,
    List<String>? completedQuizzes,
    int? calmCompletions,
    int? journalEntries,
    int? paintingCount,
    BuddyAccessory? accessory,
    int? buddyColorIndex,
    int? backgroundIndex,
  }) =>
      ProgressSnapshot(
        stars: stars ?? _snapshot.stars,
        completedStories: completedStories ?? _snapshot.completedStories,
        completedGames: completedGames ?? _snapshot.completedGames,
        completedQuizzes: completedQuizzes ?? _snapshot.completedQuizzes,
        calmCompletions: calmCompletions ?? _snapshot.calmCompletions,
        journalEntries: journalEntries ?? _snapshot.journalEntries,
        paintingCount: paintingCount ?? _snapshot.paintingCount,
        accessory: accessory ?? _snapshot.accessory,
        buddyColorIndex: buddyColorIndex ?? _snapshot.buddyColorIndex,
        backgroundIndex: backgroundIndex ?? _snapshot.backgroundIndex,
      );

  Future<void> _persist() async {
    notifyListeners();
    try {
      await _repository.save(<String, dynamic>{
        'stars': _snapshot.stars,
        'completedStories': _snapshot.completedStories,
        'completedGames': _snapshot.completedGames,
        'completedQuizzes': _snapshot.completedQuizzes,
        'calmCompletions': _snapshot.calmCompletions,
        'journalEntries': _snapshot.journalEntries,
        'paintingCount': _snapshot.paintingCount,
        'accessory': _snapshot.accessory.index,
        'buddyColorIndex': _snapshot.buddyColorIndex,
        'backgroundIndex': _snapshot.backgroundIndex,
      });
    } catch (_) {
      _error = 'Could not save progress on this device.';
      notifyListeners();
    }
  }

  static int _asInt(Object? value) =>
      value is int && value >= 0 ? value : 0;

  static List<String> _asStringList(Object? value) =>
      value is List ? value.whereType<String>().toList() : <String>[];
}

/// InheritedNotifier exposing [ProgressController] to all screens.
class ProgressScope extends InheritedNotifier<ProgressController> {
  const ProgressScope({
    super.key,
    required ProgressController controller,
    required super.child,
  }) : super(notifier: controller);
}
