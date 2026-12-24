import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/mood_entry.dart';

/// Offline-first storage for mood check-ins using SharedPreferences.
class MoodRepository {
  static const String storageKey = 'colorsense.mood_entries.v1';
  static const String themeKey = 'colorsense.theme_mode.v1';

  Future<List<MoodEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(storageKey) ?? const <String>[];
    return raw
        .map(
          (item) =>
              MoodEntry.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveEntries(List<MoodEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      storageKey,
      entries.map((entry) => jsonEncode(entry.toJson())).toList(),
    );
  }

  /// Persists the ThemeMode.index so appearance survives app restarts.
  Future<void> saveThemeIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(themeKey, index);
  }

  Future<int?> loadThemeIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(themeKey);
  }
}
