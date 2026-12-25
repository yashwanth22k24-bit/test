import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/app/colorsense_app.dart';
import 'package:colorsense/data/mood_repository.dart';
import 'package:colorsense/data/recommendations.dart';
import 'package:colorsense/models/emotion.dart';
import 'package:colorsense/models/journal_entry.dart';
import 'package:colorsense/models/mood_entry.dart';
import 'package:colorsense/providers/journal_controller.dart';
import 'package:colorsense/providers/motion_controller.dart';
import 'package:colorsense/providers/mood_controller.dart';
import 'package:colorsense/providers/painting_controller.dart';
import 'package:colorsense/providers/progress_controller.dart';
import 'package:colorsense/screens/journal_screen.dart';
import 'package:colorsense/screens/painting_studio_screen.dart';

class _FakeMoodRepository extends MoodRepository {
  List<MoodEntry> stored = <MoodEntry>[];
  @override
  Future<List<MoodEntry>> loadEntries() async => stored;
  @override
  Future<void> saveEntries(List<MoodEntry> entries) async => stored = entries;
}

class _FakeJournalRepository extends JournalRepository {
  List<JournalEntry> stored = <JournalEntry>[];
  @override
  Future<List<JournalEntry>> load() async => stored;
  @override
  Future<void> save(List<JournalEntry> entries) async => stored = entries;
}

class _FakePaintingRepository extends PaintingRepository {
  List<PaintingEntry> stored = <PaintingEntry>[];
  @override
  Future<List<PaintingEntry>> load() async => stored;
  @override
  Future<void> save(List<PaintingEntry> entries) async => stored = entries;
}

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

Widget _wrap(
  Widget child, {
  required JournalController journal,
  required PaintingController paintings,
  required ProgressController progress,
}) {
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
        child: JournalScope(
          controller: journal,
          child: PaintingScope(
            controller: paintings,
            child: MaterialApp(home: child),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('journal saves a private entry, awards a star and can delete it',
      (tester) async {
    final journal = JournalController(repository: _FakeJournalRepository());
    final paintings = PaintingController(repository: _FakePaintingRepository());
    final progress = ProgressController(repository: _FakeProgressRepository());
    addTearDown(() {
      journal.dispose();
      paintings.dispose();
      progress.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        const JournalScreen(),
        journal: journal,
        paintings: paintings,
        progress: progress,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No entries yet. Write one above whenever you feel like it!',
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'Today I felt curious.');
    await tester.ensureVisible(find.text('Save my entry'));
    await tester.pump();
    await tester.tap(find.text('Save my entry'));
    await tester.pumpAndSettle();

    expect(journal.entries.single.note, 'Today I felt curious.');
    expect(find.text('Today I felt curious.'), findsOneWidget);
    expect(progress.snapshot.stars, 1);
    expect(progress.snapshot.journalEntries, 1);

    await tester.tap(find.byTooltip('Delete entry'));
    await tester.pumpAndSettle();
    expect(journal.entries, isEmpty);
  });

  testWidgets('painting studio stores vector strokes locally and awards stars',
      (tester) async {
    final journal = JournalController(repository: _FakeJournalRepository());
    final paintings = PaintingController(repository: _FakePaintingRepository());
    final progress = ProgressController(repository: _FakeProgressRepository());
    addTearDown(() {
      journal.dispose();
      paintings.dispose();
      progress.dispose();
    });

    await tester.pumpWidget(
      _wrap(
        const PaintingStudioScreen(),
        journal: journal,
        paintings: paintings,
        progress: progress,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No paintings saved yet. Have a go above!'), findsOneWidget);
    final canvas = find.byWidgetPredicate(
      (widget) => widget is GestureDetector && widget.onPanStart != null,
    );
    expect(canvas, findsOneWidget);
    await tester.ensureVisible(canvas);
    await tester.pump();
    await tester.drag(canvas, const Offset(60, 30));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save painting'));
    await tester.pump();
    await tester.tap(find.text('Save painting'));
    await tester.pumpAndSettle();

    expect(paintings.entries.length, 1);
    expect(paintings.entries.single.strokes, isNotEmpty);
    expect(progress.snapshot.paintingCount, 1);
    expect(progress.snapshot.completedGames, contains('painting-studio'));
    expect(find.text('My saved paintings (1)'), findsOneWidget);
  });

  testWidgets('calm corner switches between breathing styles', (tester) async {
    final mood = MoodController(repository: _FakeMoodRepository());
    addTearDown(mood.dispose);
    await tester.pumpWidget(ColorSenseApp(
      controller: mood,
      journalController: JournalController(repository: _FakeJournalRepository()),
      paintingController:
          PaintingController(repository: _FakePaintingRepository()),
      progressController:
          ProgressController(repository: _FakeProgressRepository()),
      motionController: MotionController(repository: _FakeMotionRepository()),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calm').last);
    await tester.pumpAndSettle();
    expect(find.text('Balloon breathing'), findsOneWidget);

    await tester.ensureVisible(find.text('Flower'));
    await tester.pump();
    await tester.tap(find.text('Flower'));
    await tester.pumpAndSettle();
    expect(find.text('Flower breathing'), findsOneWidget);
    expect(find.text('Balloon breathing'), findsNothing);

    await tester.tap(find.text('Starry'));
    await tester.pumpAndSettle();
    expect(find.text('Starry breathing'), findsOneWidget);
  });

  test('recommendations explain their rule without diagnosing', () {
    const progress = ProgressSnapshot();
    final suggestions = recommendActivities(
      mood: EmotionId.anger,
      progress: progress,
    );
    expect(suggestions.first.reason, 'Because you picked anger');
    expect(
      suggestions.any((s) => s.title == 'Try a calm breathing activity'),
      isTrue,
    );
    expect(
      recommendationTitles(progress),
      contains('Write in your journal'),
    );
    final withJournal = ProgressSnapshot(journalEntries: 1);
    expect(
      recommendationTitles(withJournal),
      contains('Paint how you feel'),
    );
    expect(
      recommendationTitles(ProgressSnapshot(journalEntries: 1, paintingCount: 2)),
      contains('Pick another feeling to explore'),
    );
  });
}

List<String> recommendationTitles(ProgressSnapshot progress) =>
    recommendActivities(
      mood: EmotionId.happiness,
      progress: progress,
    ).map((s) => s.title).toList();
