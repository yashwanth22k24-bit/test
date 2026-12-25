/// Optional accessories children can unlock for Color Buddy.
enum BuddyAccessory {
  none('None', '✨', 0),
  bow('Rainbow Bow', '🎀', 2),
  glasses('Sunny Glasses', '🕶️', 4),
  crown('Star Crown', '👑', 8),
  scarf('Cozy Scarf', '🧣', 12),
  starHat('Dream Hat', '🎩', 18);

  const BuddyAccessory(this.label, this.emoji, this.starsRequired);

  final String label;
  final String emoji;
  final int starsRequired;
}

/// AchievementBadge awarded for local learning milestones. Never removes stars or punishes.
class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.requiredCount,
    required this.category,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final int requiredCount;
  final String category; // 'stories' | 'games' | 'checkins' | 'journal' | 'calm'

  bool isEarned(Map<String, int> counts) =>
      (counts[category] ?? 0) >= requiredCount;
}

/// All badges are computed locally from completed activities.
const List<AchievementBadge> kAchievementBadges = <AchievementBadge>[
  AchievementBadge(
    id: 'first-color',
    title: 'First Colour',
    description: 'Name how you feel once.',
    emoji: '🎨',
    requiredCount: 1,
    category: 'checkins',
  ),
  AchievementBadge(
    id: 'story-explorer',
    title: 'Story Explorer',
    description: 'Finish 3 stories.',
    emoji: '📖',
    requiredCount: 3,
    category: 'stories',
  ),
  AchievementBadge(
    id: 'calm-friend',
    title: 'Calm Friend',
    description: 'Complete 2 calm activities.',
    emoji: '🎈',
    requiredCount: 2,
    category: 'calm',
  ),
  AchievementBadge(
    id: 'game-star',
    title: 'Playful Learner',
    description: 'Finish 2 games or quizzes.',
    emoji: '🎯',
    requiredCount: 2,
    category: 'games',
  ),
  AchievementBadge(
    id: 'journal-keeper',
    title: 'Journal Keeper',
    description: 'Write or draw 2 journal entries.',
    emoji: '🗒️',
    requiredCount: 2,
    category: 'journal',
  ),
  AchievementBadge(
    id: 'story-master',
    title: 'Story Master',
    description: 'Finish 8 stories.',
    emoji: '🏆',
    requiredCount: 8,
    category: 'stories',
  ),
];
