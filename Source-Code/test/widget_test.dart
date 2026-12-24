import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/app/colorsense_app.dart';
import 'package:colorsense/data/mood_repository.dart';
import 'package:colorsense/models/mood_entry.dart';
import 'package:colorsense/providers/mood_controller.dart';

class _FakeMoodRepository extends MoodRepository {
  List<MoodEntry> stored = <MoodEntry>[];

  @override
  Future<List<MoodEntry>> loadEntries() async => stored;

  @override
  Future<void> saveEntries(List<MoodEntry> entries) async => stored = entries;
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
}
