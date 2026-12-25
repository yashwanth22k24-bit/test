import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:colorsense/data/emotion_learning.dart';
import 'package:colorsense/data/story_catalog.dart';
import 'package:colorsense/data/story_media.dart';
import 'package:colorsense/data/story_media_manifest.dart';
import 'package:colorsense/models/emotion.dart';
import 'package:colorsense/providers/motion_controller.dart';
import 'package:colorsense/providers/progress_controller.dart';
import 'package:colorsense/screens/games_screen.dart';
import 'package:colorsense/screens/story_player_screen.dart';
import 'package:colorsense/widgets/story_animation_asset.dart';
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

Widget _wrap(Widget child, ProgressController progress) {
  return ProgressScope(
    controller: progress,
    child: MotionScope(
      controller: MotionController(
        repository: _FakeMotionRepository(),
        reducedMotion: true,
      ),
      child: MaterialApp(home: child),
    ),
  );
}

void main() {
  test('emotion lessons cover all six target emotions with practical ideas', () {
    const targets = <EmotionId>[
      EmotionId.happiness,
      EmotionId.sadness,
      EmotionId.anger,
      EmotionId.fear,
      EmotionId.surprise,
      EmotionId.calmness,
    ];
    for (final emotion in targets) {
      final lesson = kEmotionLessons.firstWhere((l) => l.emotion == emotion);
      expect(lesson.situations.length, greaterThanOrEqualTo(2));
      expect(lesson.copingIdeas.length, greaterThanOrEqualTo(2));
      expect(lesson.positiveFeedback, isNotEmpty);
      final allText = [
        lesson.title,
        lesson.positiveFeedback,
        ...lesson.situations.map((s) => '${s.text} ${s.feeling}'),
        ...lesson.copingIdeas.map((c) => c.text),
      ].join(' ').toLowerCase();
      expect(allText.contains('diagnos'), isFalse);
      expect(allText.contains('disorder'), isFalse);
    }
  });

  test('recognition rounds include the correct answer among three options', () {
    final rounds = buildRecognitionRounds();
    expect(rounds.length, 6);
    for (final round in rounds) {
      expect(round.options.length, 3);
      expect(round.options, contains(round.answer));
      expect(round.situation.text, isNotEmpty);
    }
  });

  test('baseline media manifest and animation asset use Flutter fallback', () {
    expect(StoryMediaManifest.hasBundledMedia, isFalse);
    final entry = StoryMediaManifest.forStory('any-story-id');
    expect(entry.videoAsset, isNull);
    expect(entry.narrationAsset, isNull);
    expect(entry.hasAnimation, isFalse);
    expect(
      StoryMediaResolver().videoStatus(storyCatalog.first),
      StoryMediaStatus.missing,
    );
  });

  testWidgets('Everyday Feelings card, lessons and recognition reward work',
      (WidgetTester tester) async {
    final progress = ProgressController(repository: _MemProgressRepository());
    addTearDown(progress.dispose);

    await tester.pumpWidget(_wrap(const GamesScreen(), progress));
    await tester.pumpAndSettle();
    expect(find.text('Everyday Feelings'), findsOneWidget);

    await tester.ensureVisible(find.text('Everyday Feelings'));
    await tester.pump();
    await tester.tap(find.text('Everyday Feelings'));
    await tester.pumpAndSettle();

    expect(find.text('Feelings in everyday moments'), findsOneWidget);
    expect(find.textContaining('Happiness · Sunny Yellow'), findsOneWidget);
    expect(find.text('Everyday examples'), findsOneWidget);
    expect(find.text('Gentle ideas to try'), findsOneWidget);

    await tester.tap(find.text('Spot the feeling'));
    await tester.pumpAndSettle();
    expect(find.text('Situation 1 of 6'), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      final round = buildRecognitionRounds()[i];
      await tester.ensureVisible(find.text(round.answer.shortLabel));
      await tester.pump();
      await tester.tap(find.text(round.answer.shortLabel));
      await tester.pumpAndSettle();
      expect(find.textContaining('Yes! This is'), findsOneWidget);
      await tester.ensureVisible(find.text(i == 5 ? 'Finish' : 'Next situation'));
      await tester.pump();
      await tester.tap(find.text(i == 5 ? 'Finish' : 'Next situation'));
      await tester.pumpAndSettle();
    }

    expect(find.textContaining('You spotted 6 of 6'), findsOneWidget);
    expect(progress.snapshot.stars, 2);
    expect(progress.snapshot.completedGames, contains('everyday-feelings'));
  });

  testWidgets('story player handles Android lifecycle pause and resume',
      (WidgetTester tester) async {
    final progress = ProgressController(repository: _MemProgressRepository());
    addTearDown(progress.dispose);
    final media = StoryMediaController(enabled: false);
    addTearDown(media.dispose);

    await tester.pumpWidget(
      _wrap(
        StoryPlayerScreen(
          story: storyCatalog.first,
          mediaController: media,
        ),
        progress,
      ),
    );
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Video file missing'), findsOneWidget);
    expect(find.byType(StorySceneVisual), findsOneWidget);
    expect(find.byType(StoryAnimationAsset), findsOneWidget);
  });
}
