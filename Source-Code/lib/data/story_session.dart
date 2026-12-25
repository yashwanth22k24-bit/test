import '../models/story_model.dart';

/// Branching progress for one play-through of a [StoryModel].
/// Shared by the interactive reader and the animated player so choice
/// behaviour and outcomes stay identical across both experiences.
class StorySession {
  StorySession(this.story, {String? beatId})
    : beatId = beatId ?? story.startBeatId;

  final StoryModel story;
  String beatId;
  String? chosenLabel;
  String? outcome;
  StoryChoice? selectedChoice;

  StoryBeat get beat => story.beat(beatId);
  bool get isEnding => beat.isEnding;
  bool get isStart => beatId == story.startBeatId;

  List<StoryChoice> get choices => beat.choices;

  /// Records the child's response and moves to its outcome beat.
  /// Returns true when the outcome is an ending.
  bool choose(StoryChoice choice) {
    chosenLabel = choice.label;
    outcome = choice.outcome;
    selectedChoice = choice;
    beatId = choice.nextBeatId;
    return isEnding;
  }

  void goTo(String id) {
    beatId = id;
    chosenLabel = null;
    outcome = null;
    selectedChoice = null;
  }

  void restart() => goTo(story.startBeatId);

  /// Index of the current beat on the default or chosen path (0-based).
  int get stepIndex {
    if (isStart) return 0;
    if (beat.choices.isNotEmpty || beatId == 'middle') return 1;
    return 2;
  }

  /// Default next beat when a child skips instead of choosing.
  String? get defaultNextBeatId {
    if (isStart) return 'middle';
    if (beatId == 'middle' && story.beats.containsKey('end_a')) return 'end_a';
    return null;
  }
}
