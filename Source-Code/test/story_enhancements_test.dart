import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorsense/data/story_catalog.dart';
import 'package:colorsense/providers/motion_controller.dart';
import 'package:colorsense/providers/progress_controller.dart';
import 'package:colorsense/screens/story_library_screen.dart';
import 'package:colorsense/screens/story_player_screen.dart';
import 'package:colorsense/screens/story_reader_screen.dart';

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

Widget _wrap(Widget child, ProgressController progress) => ProgressScope(
      controller: progress,
      child: MotionScope(
        controller: MotionController(
          repository: _FakeMotionRepository(),
          reducedMotion: true,
        ),
        child: MaterialApp(home: child),
      ),
    );

void main() {
  test('story catalog has branching stories with no bundled media', () {
    expect(storyCatalog, hasLength(10));
    for (final story in storyCatalog) {
      expect(story.hasVideo, isFalse);
      expect(story.hasNarration, isFalse);
      final start = story.beat(story.startBeatId);
      expect(start.choices, isEmpty);
      final middle = story.beat('middle');
      expect(middle.choices.length, greaterThanOrEqualTo(2));
      for (final choice in middle.choices) {
        expect(story.beats.containsKey(choice.nextBeatId), isTrue);
        expect(story.beat(choice.nextBeatId).isEnding, isTrue);
      }
    }
  });

  testWidgets('branching reader awards stars once on completion', (
    WidgetTester tester,
  ) async {
    final progress = ProgressController(repository: _FakeProgressRepository());
    addTearDown(progress.dispose);
    final story = storyCatalog.first;

    await tester.pumpWidget(
      _wrap(StoryReaderScreen(story: story), progress),
    );
    await tester.pumpAndSettle();

    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    final choice = story.beat('middle').choices.first;
    expect(find.text(choice.label), findsOneWidget);
    await tester.tap(find.text(choice.label));
    await tester.pumpAndSettle();

    expect(find.textContaining('Story complete! +2 stars'), findsOneWidget);
    expect(progress.snapshot.stars, 2);
    expect(progress.snapshot.completedStories, contains(story.id));

    await tester.ensureVisible(find.text('Try a different choice'));
    await tester.pump();
    await tester.tap(find.text('Try a different choice'));
    await tester.pumpAndSettle();
    expect(progress.snapshot.stars, 2);
  });

  testWidgets('player reports missing video and narration explicitly', (
    WidgetTester tester,
  ) async {
    final progress = ProgressController(repository: _FakeProgressRepository());
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      _wrap(StoryPlayerScreen(story: storyCatalog.first), progress),
    );
    await tester.pumpAndSettle();

    expect(find.text('Video file missing'), findsOneWidget);
    expect(find.text('Narration audio missing'), findsOneWidget);
    expect(find.text('Text only'), findsOneWidget);
    expect(
      find.text(storyCatalog.first.beat('start').subtitle),
      findsOneWidget,
    );
    expect(find.text('Subtitle 1 of 3'), findsOneWidget);

    await tester.ensureVisible(find.text('Next subtitle'));
    await tester.pump();
    await tester.tap(find.text('Next subtitle'));
    await tester.pumpAndSettle();
    expect(find.text('Subtitle 2 of 3'), findsOneWidget);
  });

  testWidgets('story library filters by category and opens a reader', (
    WidgetTester tester,
  ) async {
    final progress = ProgressController(repository: _FakeProgressRepository());
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      _wrap(const StoryLibraryScreen(), progress),
    );
    await tester.pumpAndSettle();

    expect(find.text('Story Library'), findsOneWidget);
    expect(find.text('Sunny the Spark'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('The Kind Umbrella'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('The Kind Umbrella'), findsOneWidget);

    await tester.ensureVisible(find.text('Calmness'));
    await tester.pump();
    await tester.tap(find.text('Calmness'));
    await tester.pumpAndSettle();
    expect(find.text('The Quiet Garden'), findsOneWidget);
    expect(find.text('Sunny the Spark'), findsNothing);

    await tester.tap(find.text('The Quiet Garden'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('The Quiet Garden'), findsWidgets);
  });
}
