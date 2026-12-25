import '../models/emotion.dart';
import '../providers/progress_controller.dart';

/// One transparent, rule-based suggestion. Never a diagnosis.
class Recommendation {
  const Recommendation({
    required this.title,
    required this.reason,
    required this.emoji,
    required this.kind,
    this.emotion,
  });

  final String title;
  final String reason;
  final String emoji;
  final String kind; // 'story' | 'game' | 'calm' | 'buddy' | 'journal' | 'painting'
  final EmotionId? emotion;
}

/// Suggests activities using only the child's current mood and local progress.
/// Rules are shown to the child in plain language ("Because you picked …").
List<Recommendation> recommendActivities({
  required EmotionId mood,
  required ProgressSnapshot progress,
  int checkInsToday = 0,
}) {
  final suggestions = <Recommendation>[
    Recommendation(
      title: 'Watch the ${mood.shortLabel} story',
      reason: 'Because you picked ${mood.label.toLowerCase()}',
      emoji: '📖',
      kind: 'story',
      emotion: mood,
    ),
  ];

  if (mood == EmotionId.anger ||
      mood == EmotionId.fear ||
      mood == EmotionId.calmness ||
      mood == EmotionId.sadness ||
      mood == EmotionId.loneliness) {
    suggestions.add(
      const Recommendation(
        title: 'Try a calm breathing activity',
        reason: 'A slow breath can help big feelings feel smaller',
        emoji: '🎈',
        kind: 'calm',
      ),
    );
  } else {
    suggestions.add(
      const Recommendation(
        title: 'Play Match the Feeling',
        reason: 'A quick game for your bright mood',
        emoji: '🎯',
        kind: 'game',
      ),
    );
  }

  if (progress.journalEntries == 0) {
    suggestions.add(
      const Recommendation(
        title: 'Write in your journal',
        reason: 'A quiet place for your own words, kept on this device',
        emoji: '🗒️',
        kind: 'journal',
      ),
    );
  } else if (progress.paintingCount == 0) {
    suggestions.add(
      const Recommendation(
        title: 'Paint how you feel',
        reason: 'Colours can say things words sometimes cannot',
        emoji: '🎨',
        kind: 'painting',
      ),
    );
  } else {
    suggestions.add(
      Recommendation(
        title: 'Pick another feeling to explore',
        reason: 'You have finished ${progress.completedStories.length} '
            '${progress.completedStories.length == 1 ? 'story' : 'stories'} '
            'and painted ${progress.paintingCount} '
            '${progress.paintingCount == 1 ? 'picture' : 'pictures'} — '
            'keep exploring!',
        emoji: '✨',
        kind: 'story',
        emotion: mood == EmotionId.happiness
            ? EmotionId.surprise
            : EmotionId.happiness,
      ),
    );
  }

  return suggestions;
}
