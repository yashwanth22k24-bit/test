import '../models/emotion.dart';

/// A short, everyday example of an emotion for children aged 5–10.
class EmotionSituation {
  const EmotionSituation(this.text, this.feeling);

  /// Neutral, child-friendly description of a daily moment.
  final String text;

  /// A gentle sentence naming the feeling in that moment.
  final String feeling;
}

/// A practical, non-clinical coping idea a child can try on their own.
class EmotionCopingIdea {
  const EmotionCopingIdea(this.text);

  final String text;
}

/// Learning card for one emotion: situations, coping ideas and kind feedback.
///
/// Content is educational only — it names feelings and suggests everyday
/// habits, and makes no medical or diagnostic claims.
class EmotionLesson {
  const EmotionLesson({
    required this.emotion,
    required this.situations,
    required this.copingIdeas,
    required this.positiveFeedback,
  });

  final EmotionId emotion;
  final List<EmotionSituation> situations;
  final List<EmotionCopingIdea> copingIdeas;
  final String positiveFeedback;

  String get title => emotion.label;
}

/// Six core lessons requested for Increment I, plus two extra lessons so all
/// eight drawn `EmotionId` characters have everyday examples.
const List<EmotionLesson> kEmotionLessons = <EmotionLesson>[
  EmotionLesson(
    emotion: EmotionId.happiness,
    situations: <EmotionSituation>[
      EmotionSituation(
        'You finished a puzzle and your family cheered.',
        'That warm, bright feeling is happiness.',
      ),
      EmotionSituation(
        'A friend invited you to play outside on a sunny day.',
        'Happiness can feel light and bouncy.',
      ),
    ],
    copingIdeas: <EmotionCopingIdea>[
      EmotionCopingIdea('Notice one thing that made you smile.'),
      EmotionCopingIdea('Share the happy moment with someone you like.'),
    ],
    positiveFeedback: 'Happiness is lovely to notice and share!',
  ),
  EmotionLesson(
    emotion: EmotionId.sadness,
    situations: <EmotionSituation>[
      EmotionSituation(
        'A drawing you worked hard on got wrinkled.',
        'It is okay to feel sad when something matters to you.',
      ),
      EmotionSituation(
        'A friend moved away and you miss playing together.',
        'Sadness can be a sign that you care about someone.',
      ),
    ],
    copingIdeas: <EmotionCopingIdea>[
      EmotionCopingIdea('Ask a grown-up for a hug or a quiet minute.'),
      EmotionCopingIdea('Draw or write about what you miss.'),
    ],
    positiveFeedback: 'You noticed a sad feeling kindly — that takes courage.',
  ),
  EmotionLesson(
    emotion: EmotionId.anger,
    situations: <EmotionSituation>[
      EmotionSituation(
        'Someone took the turn you were waiting for in a game.',
        'Anger can show up when something feels unfair.',
      ),
      EmotionSituation(
        'Your tower fell down right before you took a photo.',
        'Big, hot feelings are normal; we can help them cool down.',
      ),
    ],
    copingIdeas: <EmotionCopingIdea>[
      EmotionCopingIdea('Take three slow breaths before you speak.'),
      EmotionCopingIdea('Use words like "I feel upset" and ask for help.'),
    ],
    positiveFeedback: 'Pausing before acting is a great skill to practise.',
  ),
  EmotionLesson(
    emotion: EmotionId.fear,
    situations: <EmotionSituation>[
      EmotionSituation(
        'The hallway is dim and you hear an unfamiliar noise.',
        'Fear is your body’s way of saying "let’s be careful".',
      ),
      EmotionSituation(
        'You are about to try something new in front of others.',
        'Feeling scared does not mean you cannot try a small step.',
      ),
    ],
    copingIdeas: <EmotionCopingIdea>[
      EmotionCopingIdea('Stay near a trusted grown-up and name what you see.'),
      EmotionCopingIdea('Try one tiny step, then check how you feel.'),
    ],
    positiveFeedback: 'Being brave can mean taking one small step at a time.',
  ),
  EmotionLesson(
    emotion: EmotionId.surprise,
    situations: <EmotionSituation>[
      EmotionSituation(
        'A cardboard box opens and a paper butterfly pops out!',
        'Surprise pops in when something happens unexpectedly.',
      ),
      EmotionSituation(
        'Your drawing gets hung up on the classroom wall.',
        'Surprise can feel fizzy and wonderful.',
      ),
    ],
    copingIdeas: <EmotionCopingIdea>[
      EmotionCopingIdea('Take a moment to look closely and enjoy it.'),
      EmotionCopingIdea('Say what surprised you out loud.'),
    ],
    positiveFeedback: 'Curiosity makes surprises even more fun!',
  ),
  EmotionLesson(
    emotion: EmotionId.calmness,
    situations: <EmotionSituation>[
      EmotionSituation(
        'You sit by a window and watch slow clouds drift by.',
        'Calmness feels steady and gentle.',
      ),
      EmotionSituation(
        'After running around, you rest and breathe slowly.',
        'Your body can settle down and feel calm again.',
      ),
    ],
    copingIdeas: <EmotionCopingIdea>[
      EmotionCopingIdea('Breathe in slowly, then breathe out slowly.'),
      EmotionCopingIdea('Listen for three quiet sounds around you.'),
    ],
    positiveFeedback: 'You found a peaceful moment — well done!',
  ),
  EmotionLesson(
    emotion: EmotionId.excitement,
    situations: <EmotionSituation>[
      EmotionSituation(
        'Today is your birthday and friends are coming over.',
        'Excitement is bubbly, happy energy.',
      ),
      EmotionSituation(
        'You are about to ride your bike for the first time.',
        'Excitement can make your feet want to jump!',
      ),
    ],
    copingIdeas: <EmotionCopingIdea>[
      EmotionCopingIdea('Count to five so your body feels ready.'),
      EmotionCopingIdea('Tell a friend what you are looking forward to.'),
    ],
    positiveFeedback: 'That bright energy is fun to share!',
  ),
  EmotionLesson(
    emotion: EmotionId.loneliness,
    situations: <EmotionSituation>[
      EmotionSituation(
        'Nobody is on the playground when you arrive.',
        'Loneliness is a wish to be with someone.',
      ),
      EmotionSituation(
        'You are the new child in a group game.',
        'It can help to say hello and take a turn together.',
      ),
    ],
    copingIdeas: <EmotionCopingIdea>[
      EmotionCopingIdea('Ask a grown-up or a friend to play with you.'),
      EmotionCopingIdea('Draw a picture to share with someone.'),
    ],
    positiveFeedback: 'Reaching out is a kind and brave thing to do.',
  ),
];

/// A gentle recognition round drawn from the everyday situations above.
class EmotionRecognitionRound {
  const EmotionRecognitionRound({
    required this.situation,
    required this.answer,
    required this.options,
  });

  final EmotionSituation situation;
  final EmotionId answer;
  final List<EmotionId> options;
}

/// Builds deterministic recognition rounds for the six target emotions.
List<EmotionRecognitionRound> buildRecognitionRounds() {
  const targets = <EmotionId>[
    EmotionId.happiness,
    EmotionId.sadness,
    EmotionId.anger,
    EmotionId.fear,
    EmotionId.surprise,
    EmotionId.calmness,
  ];
  return <EmotionRecognitionRound>[
    for (var i = 0; i < targets.length; i++)
      EmotionRecognitionRound(
        situation: kEmotionLessons
            .firstWhere((lesson) => lesson.emotion == targets[i])
            .situations[i % 2],
        answer: targets[i],
        options: <EmotionId>[
          targets[i],
          targets[(i + 1) % targets.length],
          targets[(i + 3) % targets.length],
        ],
      ),
  ];
}
