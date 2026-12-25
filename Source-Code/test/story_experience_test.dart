import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/data/story_catalog.dart';
import 'package:colorsense/data/story_media.dart';
import 'package:colorsense/data/story_session.dart';
import 'package:colorsense/providers/motion_controller.dart';
import 'package:colorsense/providers/progress_controller.dart';
import 'package:colorsense/screens/story_library_screen.dart';
import 'package:colorsense/screens/story_player_screen.dart';
import 'package:colorsense/widgets/emotion_character.dart';
import 'package:colorsense/widgets/story_scene_visual.dart';

class _MemProgressRepository extends ProgressRepository {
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
  Widget child,
  ProgressController progress, {
  bool reducedMotion = true,
}) {
  return ProgressScope(
    controller: progress,
    child: MotionScope(
      controller: MotionController(
        repository: _FakeMotionRepository(),
        reducedMotion: reducedMotion,
      ),
      child: MaterialApp(home: child),
    ),
  );
}

void main() {
  test('StorySession branches, records outcomes and restarts cleanly', () {
    final story = storyCatalog.first;
    final session = StorySession(story);
    expect(session.beatId, 'start');
    expect(session.stepIndex, 0);
    expect(session.isEnding, isFalse);

    session.goTo('middle');
    expect(session.stepIndex, 1);
    final choice = story.beat('middle').choices.first;
    expect(session.choose(choice), isTrue);
    expect(session.beatId, choice.nextBeatId);
    expect(session.beat.isEnding, isTrue);
    expect(session.chosenLabel, choice.label);
    expect(session.outcome, choice.outcome);
    expect(session.stepIndex, 2);

    session.restart();
    expect(session.beatId, 'start');
    expect(session.outcome, isNull);
    expect(session.isStart, isTrue);
  });

  test('StoryMediaController reports missing and unreadable local files',
      () async {
    const resolver = StoryMediaResolver();
    expect(resolver.videoStatus(storyCatalog.first), StoryMediaStatus.missing);
    expect(
      resolver.narrationStatus(storyCatalog.first),
      StoryMediaStatus.missing,
    );

    final controller = StoryMediaController(
      videoFilePath: 'C:/does-not-exist/colorsense-missing.mp4',
      narrationFilePath: 'C:/does-not-exist/colorsense-missing.mp3',
    );
    addTearDown(controller.dispose);
    await controller.load(storyCatalog.first);

    expect(controller.videoStatus, isNot(StoryMediaStatus.available));
    expect(controller.narrationStatus, isNot(StoryMediaStatus.available));
    expect(controller.video, isNull);
  });

  testWidgets('missing or corrupted media falls back to animated scene and text',
      (WidgetTester tester) async {
    final progress = ProgressController(repository: _MemProgressRepository());
    addTearDown(progress.dispose);
    final media = StoryMediaController(
      videoFilePath: 'C:/does-not-exist/colorsense-missing.mp4',
      narrationFilePath: 'C:/does-not-exist/colorsense-missing.mp3',
    );
    addTearDown(media.dispose);

    await tester.pumpWidget(
      _wrap(
        StoryPlayerScreen(story: storyCatalog.first, mediaController: media),
        progress,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Video file missing'), findsOneWidget);
    expect(find.byType(StorySceneVisual), findsOneWidget);
    expect(find.byType(EmotionCharacter), findsWidgets);
    expect(find.text('Text only'), findsOneWidget);
    expect(
      find.text(storyCatalog.first.beat('start').subtitle),
      findsOneWidget,
    );
  });

  testWidgets('player branching choice shows outcome, saves stars once, replays',
      (WidgetTester tester) async {
    final progress = ProgressController(repository: _MemProgressRepository());
    addTearDown(progress.dispose);
    final story = storyCatalog.first;
    final media = StoryMediaController(enabled: false);
    addTearDown(media.dispose);

    await tester.pumpWidget(
      _wrap(
        StoryPlayerScreen(story: story, mediaController: media),
        progress,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Subtitle 1 of 3'), findsOneWidget);
    expect(find.textContaining('Reduced motion is on'), findsOneWidget);

    await tester.ensureVisible(find.text('Next subtitle'));
    await tester.pump();
    await tester.tap(find.text('Next subtitle'));
    await tester.pumpAndSettle();
    expect(find.text('What would you like to do?'), findsOneWidget);

    final choice = story.beat('middle').choices.first;
    await tester.ensureVisible(find.text(choice.label));
    await tester.pump();
    await tester.tap(find.text(choice.label));
    await tester.pumpAndSettle();

    expect(find.textContaining('You chose: ${choice.label}'), findsOneWidget);
    expect(find.textContaining(choice.outcome), findsOneWidget);
    expect(find.textContaining('Story complete! +2 stars'), findsOneWidget);
    expect(find.textContaining(story.learningPoint), findsOneWidget);
    expect(progress.snapshot.stars, 2);
    expect(progress.snapshot.completedStories, contains(story.id));

    // Replay returns to the beginning without awarding duplicate stars.
    await tester.ensureVisible(find.text('Replay story').last);
    await tester.tap(find.text('Replay story').last);
    await tester.pumpAndSettle();
    expect(find.text('Subtitle 1 of 3'), findsOneWidget);
    expect(progress.snapshot.stars, 2);
  });

  testWidgets('story navigation works from library to reader and back',
      (WidgetTester tester) async {
    final progress = ProgressController(repository: _MemProgressRepository());
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      ProgressScope(
        controller: progress,
        child: MotionScope(
          controller: MotionController(
            repository: _FakeMotionRepository(),
            reducedMotion: true,
          ),
          child: MaterialApp(home: const StoryLibraryScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sunny the Spark'), findsOneWidget);
    await tester.tap(find.text('Sunny the Spark'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Story Library'), findsOneWidget);
  });
}
