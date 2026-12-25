import 'package:material_ui/material_ui.dart';

import 'feeling.dart';

/// The eight child-friendly emotions taught in the upgraded ColorSense.
/// Kept separate from [Feeling] so the original four-value enum and its
/// exhaustive switches remain untouched.
enum EmotionId {
  happiness('Happiness', '😊', Color(0xFFFFC94A), 'Sunny Yellow',
      'Happiness feels warm and bright, like sunshine on your face.'),
  sadness('Sadness', '😢', Color(0xFF5EB6F5), 'Rainy Blue',
      'Sadness can feel heavy. It is okay to cry and ask for a hug.'),
  anger('Anger', '😠', Color(0xFFF26B5B), 'Fiery Red',
      'Anger is a big hot feeling. Slow breaths help it cool down.'),
  fear('Fear', '😨', Color(0xFFB388EB), 'Cloudy Purple',
      'Fear makes us want to hide. A grown-up and one small step can help.'),
  surprise('Surprise', '😮', Color(0xFF54D6C4), 'Sparkle Mint',
      'Surprise pops in when something unexpected happens!'),
  excitement('Excitement', '🤩', Color(0xFFFF9F43), 'Tangerine Glow',
      'Excitement is bubbly energy that wants to jump and share.'),
  calmness('Calmness', '😌', Color(0xFF8FD3A6), 'Meadow Green',
      'Calmness feels quiet and steady, like a slow deep breath.'),
  loneliness('Loneliness', '🥺', Color(0xFF9AA8E8), 'Twilight Blue',
      'Loneliness feels like wanting a friend nearby. Reaching out helps.');

  const EmotionId(
    this.label,
    this.emoji,
    this.color,
    this.colorName,
    this.message,
  );

  final String label;
  final String emoji;
  final Color color;
  final String colorName;
  final String message;

  /// Maps the original core [Feeling] values onto their expanded emotion.
  static EmotionId fromFeeling(Feeling feeling) => switch (feeling) {
        Feeling.joy => EmotionId.happiness,
        Feeling.anger => EmotionId.anger,
        Feeling.fear => EmotionId.fear,
        Feeling.sadness => EmotionId.sadness,
      };

  static Feeling toFeeling(EmotionId emotion) => switch (emotion) {
        EmotionId.happiness => Feeling.joy,
        EmotionId.anger => Feeling.anger,
        EmotionId.fear => Feeling.fear,
        EmotionId.sadness => Feeling.sadness,
        EmotionId.surprise => Feeling.joy,
        EmotionId.excitement => Feeling.joy,
        EmotionId.calmness => Feeling.joy,
        EmotionId.loneliness => Feeling.sadness,
      };

  Color get softColor => color.withValues(alpha: 0.18);

  /// Short label suitable for compact chips and character pickers.
  String get shortLabel => switch (this) {
        EmotionId.happiness => 'Happy',
        EmotionId.sadness => 'Sad',
        EmotionId.anger => 'Angry',
        EmotionId.fear => 'Scared',
        EmotionId.surprise => 'Surprised',
        EmotionId.excitement => 'Excited',
        EmotionId.calmness => 'Calm',
        EmotionId.loneliness => 'Lonely',
      };
}
