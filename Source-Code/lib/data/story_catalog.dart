import '../models/emotion.dart';
import '../models/story_model.dart';

class _StorySpec {
  const _StorySpec({
    required this.id,
    required this.title,
    required this.emotion,
    required this.category,
    required this.learningPoint,
    required this.copingTip,
    required this.beginning,
    required this.middle,
    required this.choiceA,
    required this.outcomeA,
    required this.choiceB,
    required this.outcomeB,
    required this.endingA,
    required this.endingB,
    this.choiceC,
    this.outcomeC,
    this.endingC,
  });

  final String id;
  final String title;
  final EmotionId emotion;
  final String category;
  final String learningPoint;
  final String copingTip;
  final List<String> beginning; // [title, subtitle, emoji]
  final List<String> middle;
  final String choiceA;
  final String outcomeA;
  final String choiceB;
  final String outcomeB;
  final String? choiceC;
  final String? outcomeC;
  final List<String> endingA;
  final List<String> endingB;
  final List<String>? endingC;

  StoryModel build() {
    final thirdChoice = choiceC;
    final thirdOutcome = outcomeC;
    final thirdEnding = endingC;
    final beats = <String, StoryBeat>{
      'start': StoryBeat(
        id: 'start',
        title: beginning[0],
        subtitle: beginning[1],
        emoji: beginning[2],
        duration: const Duration(seconds: 7),
      ),
      'middle': StoryBeat(
        id: 'middle',
        title: middle[0],
        subtitle: middle[1],
        emoji: middle[2],
        duration: const Duration(seconds: 8),
        choices: <StoryChoice>[
          StoryChoice(
            id: 'a',
            label: choiceA,
            outcome: outcomeA,
            nextBeatId: 'end_a',
          ),
          StoryChoice(
            id: 'b',
            label: choiceB,
            outcome: outcomeB,
            nextBeatId: 'end_b',
          ),
          if (thirdChoice != null && thirdOutcome != null && thirdEnding != null)
            StoryChoice(
              id: 'c',
              label: thirdChoice,
              outcome: thirdOutcome,
              nextBeatId: 'end_c',
            ),
        ],
      ),
      'end_a': StoryBeat(
        id: 'end_a',
        title: endingA[0],
        subtitle: endingA[1],
        emoji: endingA[2],
        learningPoint: learningPoint,
        isEnding: true,
        duration: const Duration(seconds: 8),
      ),
      'end_b': StoryBeat(
        id: 'end_b',
        title: endingB[0],
        subtitle: endingB[1],
        emoji: endingB[2],
        learningPoint: learningPoint,
        isEnding: true,
        duration: const Duration(seconds: 8),
      ),
      if (thirdEnding != null)
        'end_c': StoryBeat(
          id: 'end_c',
          title: thirdEnding[0],
          subtitle: thirdEnding[1],
          emoji: thirdEnding[2],
          learningPoint: learningPoint,
          isEnding: true,
          duration: const Duration(seconds: 8),
        ),
    };

    return StoryModel(
      id: id,
      title: title,
      emotion: emotion,
      category: category,
      learningPoint: learningPoint,
      copingTip: copingTip,
      beats: beats,
      // No MP4 or audio files are bundled in the asset-free baseline.
      videoAsset: null,
      audioAsset: null,
      durationSeconds: 45,
    );
  }
}

const List<_StorySpec> _specs = <_StorySpec>[
  _StorySpec(
    id: 'happiness-sunny',
    title: 'Sunny the Spark',
    emotion: EmotionId.happiness,
    category: 'Happiness stories',
    learningPoint: 'Happiness grows when we notice it and share it with others.',
    copingTip: 'Take a happy stretch and share your smile with someone.',
    beginning: [
      'A little spark wakes up',
      'Sunny the Spark pops out of bed and feels warm and bright inside.',
      '☀️',
    ],
    middle: [
      'The spark spreads',
      'Sunny sees a rainbow and two friends playing. What can Sunny do?',
      '🌈',
    ],
    choiceA: 'Share a smile and join in',
    outcomeA: 'Sunny shares the fun, and the whole neighbourhood glows!',
    choiceB: 'Keep the happy feeling quietly',
    outcomeB: 'Sunny enjoys a quiet happy moment and hums a little tune.',
    choiceC: 'Draw a sunny picture',
    outcomeC: 'Sunny paints bright colours and gives the picture to a friend.',
    endingA: ['Joy grows bigger', 'Sharing happiness made Sunny and the friends feel even brighter.', '✨'],
    endingB: ['A cosy happy glow', 'Quiet happiness is wonderful too. Sunny feels calm and glad.', '😊'],
    endingC: ['A gift of sunshine', 'Sunny learned that making something can spread happiness.', '🎨'],
  ),
  _StorySpec(
    id: 'sadness-cloud',
    title: 'The Rainy Cloud',
    emotion: EmotionId.sadness,
    category: 'Understanding sadness',
    learningPoint: 'Sadness is okay. Talking about it helps the heavy feeling soften.',
    copingTip: 'It is okay to cry. Name the feeling and ask for a cozy hug.',
    beginning: [
      'A cloud feels heavy',
      'A soft cloud drifts by with quiet raindrops after a hard day.',
      '☁️',
    ],
    middle: [
      'The rain is welcome',
      'A friendly umbrella opens nearby. What does the cloud do next?',
      '🌧️',
    ],
    choiceA: 'Let the tears fall and talk',
    outcomeA: 'The cloud tells a friend about the hard day and feels lighter.',
    choiceB: 'Hide the rain for a while',
    outcomeB: 'The cloud rests quietly until it feels ready to talk.',
    endingA: ['A gentle peek of sun', 'After the rain, the cloud sees a warm ray of sun.', '🌤️'],
    endingB: ['Rest first, talk later', 'Taking a quiet break helped the cloud feel safe.', '🫂'],
  ),
  _StorySpec(
    id: 'anger-volcano',
    title: 'The Little Volcano',
    emotion: EmotionId.anger,
    category: 'Managing anger',
    learningPoint: 'Slow breaths help a hot angry feeling cool down safely.',
    copingTip: 'Stop, take three slow breaths, and let the hot feeling cool down.',
    beginning: [
      'A rumble starts',
      'A tiny volcano feels a big rumble when the toy tower falls.',
      '🌋',
    ],
    middle: [
      'Hot steam rises',
      'The volcano wants to shout. What can it try instead?',
      '💨',
    ],
    choiceA: 'Blow three slow puffs',
    outcomeA: 'Puff, puff, puff — the rumble gets smaller and smaller.',
    choiceB: 'Stomp and yell loudly',
    outcomeB: 'The rumble feels bigger, so the volcano takes a step back to be safe.',
    endingA: ['The mountain rests', 'The volcano feels calm and can rebuild the tower.', '🌿'],
    endingB: ['A safe little pause', 'Taking space kept everyone safe, and then slow puffs helped.', '🍃'],
  ),
  _StorySpec(
    id: 'fear-balloon',
    title: 'The Brave Balloon',
    emotion: EmotionId.fear,
    category: 'Facing fears',
    learningPoint: 'Being brave means taking one small step, often with a helper.',
    copingTip: 'Hold a grown-up\'s hand and breathe in slowly like filling a balloon.',
    beginning: [
      'The room feels big',
      'A little balloon trembles when the lights go out in a new place.',
      '🎈',
    ],
    middle: [
      'A gentle light',
      'A friendly hand offers help. What does the balloon choose?',
      '🔦',
    ],
    choiceA: 'Hold the hand and take one step',
    outcomeA: 'The balloon floats steady with a helper beside it.',
    choiceB: 'Peek from the doorway',
    outcomeB: 'The balloon watches first, then feels ready for a tiny step.',
    endingA: ['Brave together', 'The balloon discovers it can be brave one step at a time.', '🦁'],
    endingB: ['Brave at your own pace', 'Peeking first was a gentle way to feel safe.', '✨'],
  ),
  _StorySpec(
    id: 'surprise-pop',
    title: 'The Surprise Pop',
    emotion: EmotionId.surprise,
    category: 'Surprises',
    learningPoint: 'Surprise can feel big and fun, and we can take a moment to notice it.',
    copingTip: 'Take one slow breath and say what surprised you.',
    beginning: [
      'A mysterious box',
      'Milo finds a tiny wrapped box with ribbons on the table.',
      '🎁',
    ],
    middle: [
      'Pop! What is inside?',
      'The box gives a little wiggle. How does Milo respond?',
      '😮',
    ],
    choiceA: 'Open it with a friend',
    outcomeA: 'Out pops a paper butterfly! Both friends giggle together.',
    choiceB: 'Pause and listen first',
    outcomeB: 'Milo takes a breath, smiles, and then opens it slowly.',
    endingA: ['A happy surprise', 'Surprises feel even nicer when shared.', '🦋'],
    endingB: ['Curious and calm', 'Slowing down helped Milo enjoy the surprise.', '🌟'],
  ),
  _StorySpec(
    id: 'excitement-parade',
    title: 'The Bubbly Parade',
    emotion: EmotionId.excitement,
    category: 'Excitement',
    learningPoint: 'Excitement is fun energy; we can enjoy it and still take turns.',
    copingTip: 'Jump three times, then take one slow breath to enjoy the moment.',
    beginning: [
      'Bubbly morning',
      'Pip wakes up with wiggly excitement — today is parade day!',
      '🤩',
    ],
    middle: [
      'So much to do',
      'Pip wants to lead, dance and carry the banner all at once. What now?',
      '🎺',
    ],
    choiceA: 'Pick one job and share the rest',
    outcomeA: 'Pip leads the first song and friends take turns with the banner.',
    choiceB: 'Take three bouncy jumps',
    outcomeB: 'The wiggles settle into a big grin and Pip feels ready to play.',
    endingA: ['The happiest parade', 'Sharing the fun made the parade sparkle even more.', '🎉'],
    endingB: ['Ready to go', 'Letting the excitement out gently helped Pip feel steady.', '🌈'],
  ),
  _StorySpec(
    id: 'calmness-garden',
    title: 'The Quiet Garden',
    emotion: EmotionId.calmness,
    category: 'Calmness',
    learningPoint: 'Calmness helps us notice small beautiful things and breathe slowly.',
    copingTip: 'Breathe in like smelling a flower, breathe out like blowing a leaf.',
    beginning: [
      'A quiet path',
      'Nia walks into a garden where the leaves sway very slowly.',
      '🌿',
    ],
    middle: [
      'Two gentle choices',
      'Nia sees a comfy bench and a gently bubbling pond. Where to rest?',
      '🌼',
    ],
    choiceA: 'Sit and smell the flowers',
    outcomeA: 'Nia breathes in slowly and watches a butterfly drift by.',
    choiceB: 'Listen to the water',
    outcomeB: 'The soft bubble sounds help Nia\'s shoulders relax.',
    endingA: ['Flower breathing', 'Nia feels calm and carries the quiet feeling home.', '😌'],
    endingB: ['A peaceful moment', 'Listening gently made the garden feel extra safe.', '🫧'],
  ),
  _StorySpec(
    id: 'loneliness-star',
    title: 'The Little Star',
    emotion: EmotionId.loneliness,
    category: 'Loneliness',
    learningPoint: 'When we feel lonely, reaching out can help us find connection.',
    copingTip: 'Say hello to someone, or ask a grown-up for a cuddle.',
    beginning: [
      'A star far away',
      'A little star twinkles alone at the edge of the night sky.',
      '🌙',
    ],
    middle: [
      'A friendly glow',
      'Another star shines nearby. What does the little star do?',
      '⭐',
    ],
    choiceA: 'Say a gentle hello',
    outcomeA: 'The two stars make a bright constellation together.',
    choiceB: 'Ask a friendly moon',
    outcomeB: 'The moon listens and sends warm light across the sky.',
    endingA: ['A sky full of friends', 'One small hello turned loneliness into togetherness.', '✨'],
    endingB: ['Warm company', 'Asking for comfort helped the star feel less alone.', '🌕'],
  ),
  _StorySpec(
    id: 'friendship-kite',
    title: 'The Two Kites',
    emotion: EmotionId.happiness,
    category: 'Friendship',
    learningPoint: 'Friends take turns, listen and cheer each other on.',
    copingTip: 'Ask a friend, "Would you like to play together?"',
    beginning: [
      'Windy hill',
      'Ava and Ben bring kites to the hill, but only one spool at a time.',
      '🪁',
    ],
    middle: [
      'A choice in the breeze',
      'The wind is perfect. How can they both enjoy it?',
      '💛',
    ],
    choiceA: 'Take turns flying and cheering',
    outcomeA: 'Each kite dances in the sky while the other friend claps.',
    choiceB: 'Fly them side by side',
    outcomeB: 'They hold the strings together and laugh at the wobbly loops.',
    endingA: ['Best kite day', 'Taking turns made the day fun for both friends.', '🤝'],
    endingB: ['Together in the wind', 'Playing together turned a tricky moment into a memory.', '🌤️'],
  ),
  _StorySpec(
    id: 'kindness-umbrella',
    title: 'The Kind Umbrella',
    emotion: EmotionId.calmness,
    category: 'Kindness',
    learningPoint: 'Small kind acts can warm someone else\'s whole day.',
    copingTip: 'Try one small kind thing: share, help, or say something nice.',
    beginning: [
      'A drizzly walk',
      'Sam sees a friend walking in the rain without an umbrella.',
      '☔',
    ],
    middle: [
      'A little kindness',
      'Sam has one big umbrella. What could Sam do?',
      '💚',
    ],
    choiceA: 'Invite the friend to share it',
    outcomeA: 'They walk together under the umbrella, laughing at the puddles.',
    choiceB: 'Offer a dry tissue and a smile',
    outcomeB: 'The friend smiles back and they walk side by side.',
    endingA: ['Two dry friends', 'Sharing made a rainy day feel bright and kind.', '🌈'],
    endingB: ['A warm smile', 'Even a tiny kind gesture can help someone feel cared for.', '😊'],
  ),
];

/// All offline stories available in the upgraded ColorSense.
final List<StoryModel> storyCatalog = <StoryModel>[
  for (final spec in _specs) spec.build(),
];

/// Categories shown in the Story Library filters.
const List<String> storyCategories = <String>[
  'All',
  'Happiness stories',
  'Understanding sadness',
  'Managing anger',
  'Facing fears',
  'Surprises',
  'Excitement',
  'Calmness',
  'Loneliness',
  'Friendship',
  'Kindness',
];
