import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/app/colorsense_app.dart';
import 'package:colorsense/data/mood_repository.dart';
import 'package:colorsense/models/emotion.dart';
import 'package:colorsense/models/journal_entry.dart';
import 'package:colorsense/models/mood_entry.dart';
import 'package:colorsense/models/story_model.dart';
import 'package:colorsense/providers/journal_controller.dart';
import 'package:colorsense/providers/mood_controller.dart';
import 'package:colorsense/providers/motion_controller.dart';
import 'package:colorsense/providers/painting_controller.dart';
import 'package:colorsense/providers/progress_controller.dart';
import 'package:colorsense/screens/games_screen.dart';
import 'package:colorsense/screens/story_player_screen.dart';

class _MemMoodRepo extends MoodRepository {
  List<MoodEntry> entries = <MoodEntry>[];
  int? theme;

  @override
  Future<List<MoodEntry>> loadEntries() async => entries;

  @override
  Future<void> saveEntries(List<MoodEntry> value) async => entries = value;

  @override
  Future<int?> loadThemeIndex() async => theme;

  @override
  Future<void> saveThemeIndex(int index) async => theme = index;
}

class _MemProgressRepo extends ProgressRepository {
  Map<String, dynamic> data = <String, dynamic>{};

  @override
  Future<Map<String, dynamic>> load() async => data;

  @override
  Future<void> save(Map<String, dynamic> value) async => data = value;
}

class _MemMotionRepo extends MotionRepository {
  bool? saved = true;

  @override
  Future<bool?> loadReducedMotion() async => saved;

  @override
  Future<void> saveReducedMotion(bool value) async => saved = value;
}

class _MemJournalRepo extends JournalRepository {
  List<JournalEntry> items = <JournalEntry>[];

  @override
  Future<List<JournalEntry>> load() async => items;

  @override
  Future<void> save(List<JournalEntry> value) async => items = value;
}

class _MemPaintingRepo extends PaintingRepository {
  List<PaintingEntry> items = <PaintingEntry>[];

  @override
  Future<List<PaintingEntry>> load() async => items;

  @override
  Future<void> save(List<PaintingEntry> value) async => items = value;
}

void main() {
  testWidgets('Rewards and Customization screens are reachable from Feel', (
    WidgetTester tester,
  ) async {
    final mood = MoodController(repository: _MemMoodRepo());
    final progress = ProgressController(repository: _MemProgressRepo());
    final motion = MotionController(
      repository: _MemMotionRepo(),
      reducedMotion: true,
    );
    final journal = JournalController(repository: _MemJournalRepo());
    final paintings = PaintingController(repository: _MemPaintingRepo());
    addTearDown(() {
      mood.dispose();
      progress.dispose();
      motion.dispose();
      journal.dispose();
      paintings.dispose();
    });

    await tester.pumpWidget(
      ColorSenseApp(
        controller: mood,
        progressController: progress,
        motionController: motion,
        journalController: journal,
        paintingController: paintings,
      ),
    );
    await tester.pumpAndSettle();

    final rewardsButton = find.text('See my rewards');
    await tester.scrollUntilVisible(
      rewardsButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(rewardsButton);
    await tester.pumpAndSettle();

    expect(find.text('My Rewards'), findsOneWidget);
    final customizeButton = find.text('Dress up Color Buddy');
    expect(customizeButton, findsOneWidget);

    await tester.tap(customizeButton);
    await tester.pumpAndSettle();
    expect(find.text('Buddy colour'), findsOneWidget);
    expect(find.text('Accessories'), findsOneWidget);
  });

  testWidgets('Games hub opens Feelings Quiz', (WidgetTester tester) async {
    final progress = ProgressController(repository: _MemProgressRepo());
    final motion = MotionController(
      repository: _MemMotionRepo(),
      reducedMotion: true,
    );
    addTearDown(() {
      progress.dispose();
      motion.dispose();
    });

    await tester.pumpWidget(
      ProgressScope(
        controller: progress,
        child: MotionScope(
          controller: motion,
          child: const MaterialApp(home: GamesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final quizCard = find.text('Feelings Quiz');
    await tester.scrollUntilVisible(
      quizCard,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(quizCard);
    await tester.pumpAndSettle();

    expect(find.text('A little quiz about feelings'), findsOneWidget);
    expect(find.text('Question 1 of 8'), findsOneWidget);
  });

  testWidgets('Parent screen toggles and persists reduced motion', (
    WidgetTester tester,
  ) async {
    final motionRepo = _MemMotionRepo()..saved = false;
    final mood = MoodController(repository: _MemMoodRepo());
    final progress = ProgressController(repository: _MemProgressRepo());
    final motion = MotionController(
      repository: motionRepo,
      reducedMotion: false,
    );
    final journal = JournalController(repository: _MemJournalRepo());
    final paintings = PaintingController(repository: _MemPaintingRepo());
    addTearDown(() {
      mood.dispose();
      progress.dispose();
      motion.dispose();
      journal.dispose();
      paintings.dispose();
    });

    await tester.pumpWidget(
      ColorSenseApp(
        controller: mood,
        progressController: progress,
        motionController: motion,
        journalController: journal,
        paintingController: paintings,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Parent'));
    await tester.pumpAndSettle();

    final toggle = find.text('Reduced motion');
    expect(toggle, findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(motion.reducedMotion, isTrue);
    expect(motionRepo.saved, isTrue);
  });

  test('StoryMediaResolver reports missing media when story has no files', () {
    const story = StoryModel(
      id: 'missing-test',
      title: 'Test',
      emotion: EmotionId.calmness,
      category: 'Calmness',
      learningPoint: 'Pause and breathe.',
      copingTip: 'Take one slow breath.',
      beats: <String, StoryBeat>{},
    );
    const resolver = StoryMediaResolver();
    expect(resolver.videoStatus(story), StoryMediaStatus.missing);
    expect(resolver.narrationStatus(story), StoryMediaStatus.missing);
  });
}
