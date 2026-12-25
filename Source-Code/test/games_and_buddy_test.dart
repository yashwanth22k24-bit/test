import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/data/mood_repository.dart';
import 'package:colorsense/models/mood_entry.dart';
import 'package:colorsense/providers/motion_controller.dart';
import 'package:colorsense/providers/mood_controller.dart';
import 'package:colorsense/providers/progress_controller.dart';
import 'package:colorsense/screens/buddy_screen.dart';
import 'package:colorsense/screens/games_screen.dart';

class _FakeProgressRepository extends ProgressRepository {
  Map<String, dynamic> stored = <String, dynamic>{};

  @override
  Future<Map<String, dynamic>> load() async => stored;

  @override
  Future<void> save(Map<String, dynamic> data) async => stored = data;
}

class _FakeMotionRepository extends MotionRepository {
  @override
  Future<bool?> loadReducedMotion() async => true;

  @override
  Future<void> saveReducedMotion(bool value) async {}
}

class _FakeMoodRepository extends MoodRepository {
  List<MoodEntry> stored = <MoodEntry>[];
  @override
  Future<List<MoodEntry>> loadEntries() async => stored;
  @override
  Future<void> saveEntries(List<MoodEntry> entries) async => stored = entries;
}

Widget _wrap(Widget child, ProgressController progress) {
  final mood = MoodController(repository: _FakeMoodRepository());
  return MoodScope(
    controller: mood,
    child: ProgressScope(
      controller: progress,
      child: MotionScope(
        controller: MotionController(
          repository: _FakeMotionRepository(),
          reducedMotion: true,
        ),
        child: MaterialApp(home: child),
      ),
    ),
  );
}

void main() {
  testWidgets('Color Buddy greets the child and responds to questions', (
    WidgetTester tester,
  ) async {
    final progress = ProgressController(repository: _FakeProgressRepository());
    addTearDown(progress.dispose);
    var libraryOpened = false;

    await tester.pumpWidget(
      _wrap(
        BuddyScreen(
          onOpenStory: () => libraryOpened = true,
        ),
        progress,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Color Buddy'), findsOneWidget);
    expect(find.textContaining('I am Color Buddy'), findsOneWidget);

    await tester.tap(find.text('I need a calm idea'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Breathe in like smelling'), findsOneWidget);

    await tester.ensureVisible(find.text('Explore the story library'));
    await tester.pump();
    await tester.tap(find.text('Explore the story library'));
    expect(libraryOpened, isTrue);
  });

  testWidgets('games hub opens emotion detective without a camera', (
    WidgetTester tester,
  ) async {
    final progress = ProgressController(repository: _FakeProgressRepository());
    addTearDown(progress.dispose);

    await tester.pumpWidget(_wrap(const GamesScreen(), progress));
    await tester.pumpAndSettle();

    expect(find.text('Match the Feeling'), findsOneWidget);
    expect(find.text('Colour Sorter'), findsOneWidget);
    expect(find.text('Feeling Memory'), findsOneWidget);
    expect(find.text('Emotion Detective'), findsOneWidget);

    await tester.ensureVisible(find.text('Emotion Detective'));
    await tester.pump();
    await tester.tap(find.text('Emotion Detective'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No camera is used'), findsOneWidget);
    expect(find.text('Which feeling is it?'), findsOneWidget);
    await tester.tap(find.byType(ActionChip).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.textContaining('Yes!').evaluate().isNotEmpty ||
          find.textContaining('Good try!').evaluate().isNotEmpty,
      isTrue,
    );
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
  });

  testWidgets('Match the Feeling awards stars after finishing all rounds', (
    WidgetTester tester,
  ) async {
    final progress = ProgressController(repository: _FakeProgressRepository());
    addTearDown(progress.dispose);

    await tester.pumpWidget(_wrap(const GamesScreen(), progress));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Match the Feeling'));
    await tester.pumpAndSettle();

    expect(find.text('Round 1 of 5'), findsOneWidget);
    for (var round = 0; round < 5; round++) {
      await tester.tap(find.byType(ActionChip).first);
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
    }
    expect(progress.snapshot.completedGames, contains('match-feeling'));
    expect(progress.snapshot.stars, 2);
  });
}
