import '../models/feeling.dart';

/// One illustrated beat in a short story.
class StoryScene {
  const StoryScene({
    required this.emoji,
    required this.title,
    required this.caption,
  });

  final String emoji;
  final String title;
  final String caption;
}

/// A three-scene animated story plus one simple coping idea.
class Story {
  const Story({
    required this.feeling,
    required this.title,
    required this.scenes,
    required this.copingTip,
  });

  final Feeling feeling;
  final String title;
  final List<StoryScene> scenes;
  final String copingTip;
}

const Map<Feeling, Story> stories = <Feeling, Story>{
  Feeling.joy: Story(
    feeling: Feeling.joy,
    title: 'Sunny the Spark',
    copingTip: 'Take a happy stretch and share your smile with someone.',
    scenes: [
      StoryScene(
        emoji: '☀️',
        title: 'A little spark wakes up',
        caption:
            'Sunny the Spark pops out of bed and feels warm and bright inside.',
      ),
      StoryScene(
        emoji: '🌈',
        title: 'The spark spreads',
        caption:
            'Sunny paints a rainbow across the sky and giggles with friends.',
      ),
      StoryScene(
        emoji: '✨',
        title: 'Joy grows bigger',
        caption: 'When Sunny shares the fun, the whole neighbourhood glows.',
      ),
    ],
  ),
  Feeling.anger: Story(
    feeling: Feeling.anger,
    title: 'The Little Volcano',
    copingTip:
        'Stop, take three slow breaths, and let the hot feeling cool down.',
    scenes: [
      StoryScene(
        emoji: '🌋',
        title: 'A rumble starts',
        caption: 'A tiny volcano feels a big rumble when the toy tower falls.',
      ),
      StoryScene(
        emoji: '💨',
        title: 'Puff, puff, puff',
        caption:
            'The volcano blows three slow puffs of steam instead of shouting.',
      ),
      StoryScene(
        emoji: '🌿',
        title: 'The mountain rests',
        caption: 'The rumble gets smaller and the volcano feels calm again.',
      ),
    ],
  ),
  Feeling.fear: Story(
    feeling: Feeling.fear,
    title: 'The Brave Balloon',
    copingTip:
        'Hold a grown-up\'s hand and breathe in slowly like filling a balloon.',
    scenes: [
      StoryScene(
        emoji: '🎈',
        title: 'The room feels big',
        caption:
            'A little balloon trembles when the lights go out in a new place.',
      ),
      StoryScene(
        emoji: '🔦',
        title: 'A gentle light',
        caption: 'A friendly hand shines a small light and breathes with the balloon.',
      ),
      StoryScene(
        emoji: '🦁',
        title: 'Brave together',
        caption: 'The balloon floats steady and discovers it can be brave one step at a time.',
      ),
    ],
  ),
  Feeling.sadness: Story(
    feeling: Feeling.sadness,
    title: 'The Rainy Cloud',
    copingTip: 'It is okay to cry. Name the feeling and ask for a cozy hug.',
    scenes: [
      StoryScene(
        emoji: '☁️',
        title: 'A cloud feels heavy',
        caption:
            'A soft cloud drifts by with quiet raindrops after a hard day.',
      ),
      StoryScene(
        emoji: '🌧️',
        title: 'The rain is welcome',
        caption: 'The cloud lets the tears fall and a friendly umbrella opens.',
      ),
      StoryScene(
        emoji: '🌤️',
        title: 'A gentle peek of sun',
        caption: 'After the rain, the cloud feels lighter and sees a warm ray of sun.',
      ),
    ],
  ),
};
