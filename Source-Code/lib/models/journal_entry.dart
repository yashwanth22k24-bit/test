import '../models/emotion.dart';

/// One private, on-device journal entry (Prompt 15).
/// Contains no identity fields and is never transmitted anywhere.
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.createdAt,
    required this.emotion,
    required this.prompt,
    required this.note,
  });

  final String id;
  final DateTime createdAt;
  final EmotionId emotion;
  final String prompt;
  final String note;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'emotion': emotion.name,
        'prompt': prompt,
        'note': note,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    final parsed = DateTime.tryParse(
      json['createdAt'] is String ? json['createdAt'] as String : '',
    );
    final emotionName = json['emotion'] is String ? json['emotion'] as String : '';
    final matches =
        EmotionId.values.where((e) => e.name == emotionName).toList();
    final emotion =
        matches.isEmpty ? EmotionId.happiness : matches.first;
    return JournalEntry(
      id: json['id'] is String && (json['id'] as String).isNotEmpty
          ? json['id'] as String
          : DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: parsed ?? DateTime.now(),
      emotion: emotion,
      prompt: json['prompt'] is String ? json['prompt'] as String : '',
      note: json['note'] is String ? json['note'] as String : '',
    );
  }
}
