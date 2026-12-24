import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/app/colorsense_app.dart';
import 'package:colorsense/data/mood_repository.dart';
import 'package:colorsense/models/feeling.dart';
import 'package:colorsense/models/mood_entry.dart';
import 'package:colorsense/providers/mood_controller.dart';

class _FakeMoodRepository extends MoodRepository {
  _FakeMoodRepository({this.themeIndex});

  List<MoodEntry> stored = <MoodEntry>[];
  int? themeIndex;

  @override
  Future<List<MoodEntry>> loadEntries() async => stored;

  @override
  Future<void> saveEntries(List<MoodEntry> entries) async => stored = entries;

  @override
  Future<int?> loadThemeIndex() async => themeIndex;

  @override
  Future<void> saveThemeIndex(int index) async => themeIndex = index;
}

void main() {
  testWidgets('ColorSense app shows four bottom navigation destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ColorSenseApp());
    await tester.pump();

    expect(find.text('ColorSense'), findsOneWidget);
    expect(find.text('Feel'), findsOneWidget);
    expect(find.text('Stories'), findsOneWidget);
    expect(find.text('Calm'), findsOneWidget);
    expect(find.text('Parent'), findsOneWidget);
  });

  testWidgets('tapping a colour logs a check-in and opens the story action', (
    WidgetTester tester,
  ) async {
    final controller = MoodController(repository: _FakeMoodRepository());
    addTearDown(controller.dispose);
    await tester.pumpWidget(ColorSenseApp(controller: controller));
    await tester.pumpAndSettle();

    final joyBubble = find.ancestor(
      of: find.text('Joy'),
      matching: find.byType(InkWell),
    );
    await tester.tap(joyBubble);
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.pump();

    expect(controller.entries, hasLength(1));
    expect(controller.entries.single.feeling.name, 'joy');
    expect(find.text('You picked Joy!'), findsOneWidget);
    expect(find.text('Watch a story'), findsOneWidget);

    await tester.tap(find.text('Watch a story'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Sunny the Spark'), findsOneWidget);
    expect(find.text('Scene 1 of 3'), findsOneWidget);

    await tester.ensureVisible(find.text('Next scene'));
    await tester.pump();
    await tester.tap(find.text('Next scene'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Scene 2 of 3'), findsOneWidget);
    await tester.ensureVisible(find.text('Next scene'));
    await tester.pump();
    await tester.tap(find.text('Next scene'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.ensureVisible(find.text('See a coping tip'));
    await tester.pump();
    await tester.tap(find.text('See a coping tip'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('A gentle idea'), findsOneWidget);
    expect(find.text('Try a calm activity'), findsOneWidget);
  });

  testWidgets('calm breathing activity can be started and saved', (
    WidgetTester tester,
  ) async {
    final controller = MoodController(repository: _FakeMoodRepository());
    addTearDown(controller.dispose);
    await controller.addEntry(Feeling.anger);
    await tester.pumpWidget(ColorSenseApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calm').last);
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Calm Corner'), findsOneWidget);
    expect(find.text('Balloon breathing'), findsOneWidget);
    expect(find.text('Ready when you are'), findsOneWidget);

    await tester.ensureVisible(find.text('Start breathing'));
    await tester.pump();
    await tester.tap(find.text('Start breathing'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Breathe in…'), findsOneWidget);

    await tester.ensureVisible(find.text('I did it!'));
    await tester.pump();
    await tester.tap(find.text('I did it!'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(controller.entries.single.activityCompleted, isTrue);
    expect(find.textContaining('Your calm activity is saved'), findsOneWidget);
  });

  testWidgets('parent tab shows weekly summary and loads sample data', (
    WidgetTester tester,
  ) async {
    final controller = MoodController(repository: _FakeMoodRepository());
    addTearDown(controller.dispose);
    await tester.pumpWidget(ColorSenseApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Parent').last);
    await tester.pumpAndSettle();

    expect(find.text('Weekly pattern'), findsOneWidget);
    expect(find.text('Feeling breakdown'), findsOneWidget);
    expect(
      find.textContaining('No check-ins in the last 7 days'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Load sample week'));
    await tester.pump();
    await tester.tap(find.text('Load sample week'));
    await tester.pumpAndSettle();

    expect(controller.entries, isNotEmpty);
    expect(find.textContaining('appeared most often'), findsOneWidget);
  });

  testWidgets('dark theme can be chosen and persisted', (
    WidgetTester tester,
  ) async {
    final repository = _FakeMoodRepository(themeIndex: ThemeMode.light.index)
      ..stored = <MoodEntry>[];
    final controller = MoodController(repository: repository);
    addTearDown(controller.dispose);
    await tester.pumpWidget(ColorSenseApp(controller: controller));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('ColorSense'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('Parent').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dark'));
    await tester.pump();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(repository.themeIndex, ThemeMode.dark.index);
    expect(
      Theme.of(tester.element(find.text('Dark'))).brightness,
      Brightness.dark,
    );
    expect(find.text('Parent View'), findsOneWidget);
  });
}
