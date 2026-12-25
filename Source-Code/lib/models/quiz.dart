/// One gentle, factual question about feelings and coping (Prompt 20).
/// Never a psychological test or a diagnosis.
class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String explanation;
}

const List<QuizQuestion> kQuizQuestions = <QuizQuestion>[
  QuizQuestion(
    prompt: 'Which feeling might appear when a friend shares a giggle?',
    options: <String>['Happiness', 'Fear', 'Loneliness'],
    answerIndex: 0,
    explanation: 'Happiness often shows up with smiles and giggles.',
  ),
  QuizQuestion(
    prompt: 'Which colour often matches a calm, quiet feeling?',
    options: <String>['Bright red', 'Soft green', 'Electric orange'],
    answerIndex: 1,
    explanation: 'Soft green can remind us of a quiet, peaceful place.',
  ),
  QuizQuestion(
    prompt: 'What can help when a big feeling feels overwhelming?',
    options: <String>[
      'Slow breathing',
      'Holding it inside forever',
      'Ignoring your body',
    ],
    answerIndex: 0,
    explanation: 'Slow breathing gives your body a gentle pause.',
  ),
  QuizQuestion(
    prompt: 'A new, dark room might make someone feel…',
    options: <String>['Surprised', 'Fearful', 'Calm'],
    answerIndex: 1,
    explanation: 'Fear is a normal response to something unfamiliar.',
  ),
  QuizQuestion(
    prompt: 'Is it okay to feel sad sometimes?',
    options: <String>[
      'No, sadness is bad',
      'Yes, every feeling is welcome',
      'Only on rainy days',
    ],
    answerIndex: 1,
    explanation: 'All feelings are welcome. Sadness can ask for care and rest.',
  ),
  QuizQuestion(
    prompt: 'When a block tower falls after hours of building, what might show up?',
    options: <String>['Anger', 'Calmness', 'Excitement'],
    answerIndex: 0,
    explanation: 'Anger can show up when something we worked on breaks.',
  ),
  QuizQuestion(
    prompt: 'What is one kind thing to do when a friend feels lonely?',
    options: <String>[
      'Walk away',
      'Invite them to play',
      'Tell them to stop feeling that way',
    ],
    answerIndex: 1,
    explanation: 'Inviting someone to play can help them feel included.',
  ),
  QuizQuestion(
    prompt: 'Which feeling might bounce and sparkle on parade day?',
    options: <String>['Excitement', 'Sadness', 'Loneliness'],
    answerIndex: 0,
    explanation: 'Excitement brings lots of lively energy!',
  ),
];
