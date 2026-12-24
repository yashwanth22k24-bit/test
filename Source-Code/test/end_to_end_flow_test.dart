import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/app/colorsense_app.dart';
import 'package:colorsense/data/mood_repository.dart';
import 'package:colorsense/models/feeling.dart';
import 'package:colorsense/models/mood_entry.dart';
import 'package:colorsense/providers/mood_controller.dart';

class _InMemoryRepository extends MoodRepository {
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
  testWidgets('full child-to-parent flow saves offline and switches theme', (
    WidgetTester tester,
  ) async {
    final repository = _InMemoryRepository();
    final controller = MoodController(repository: repository);
    addTearDown(controller.dispose);
    await tester.pumpWidget(ColorSenseApp(controller: controller));
    await tester.pumpAndSettle();

    // 1. Child picks a colour on the Feel tab.
    final joyBubble = find.ancestor(
      of: find.text('Joy'),
      matching: find.byType(InkWell),
    );
    await tester.tap(joyBubble);
    await tester.pumpAndSettle();
    expect(repository.stored, hasLength(1));
    expect(repository.stored.single.feeling, Feeling.joy);

    // 2. Child opens an animated story and reaches the coping tip.
    await tester.tap(find.text('Watch a story'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Sunny the Spark'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.text('Next scene'));
      await tester.pump();
      await tester.tap(find.text('Next scene'));
      await tester.pump(const Duration(milliseconds: 450));
    }
    await tester.ensureVisible(find.text('See a coping tip'));
    await tester.pump();
    await tester.tap(find.text('See a coping tip'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Try a calm activity'), findsOneWidget);

    // 3. Child completes the calm breathing activity.
    await tester.ensureVisible(find.text('Try a calm activity'));
    await tester.pump();
    await tester.tap(find.text('Try a calm activity'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.ensureVisible(find.text('Start breathing'));
    await tester.pump();
    await tester.tap(find.text('Start breathing'));
    await tester.pump(const Duration(seconds: 3));
    await tester.ensureVisible(find.text('I did it!'));
    await tester.pump();
    await tester.tap(find.text('I did it!'));
    await tester.pumpAndSettle();
    expect(repository.stored.single.activityCompleted, isTrue);

    // 4. Parent sees the weekly summary and chooses dark appearance.
    await tester.tap(find.text('Parent').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Joy appeared most often (1 of 1 check-ins)'),
      findsOneWidget,
    );
    expect(find.textContaining('100% of check-ins'), findsOneWidget);

    await tester.ensureVisible(find.text('Dark'));
    await tester.pump();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(repository.themeIndex, ThemeMode.dark.index);
    expect(
      Theme.of(tester.element(find.text('Parent View'))).brightness,
      Brightness.dark,
    );
  });
}
