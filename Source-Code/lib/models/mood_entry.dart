import 'feeling.dart';

/// One offline check-in made by the child.
class MoodEntry {
  const MoodEntry({
    required this.id,
    required this.feeling,
    required this.createdAt,
    this.activityCompleted = false,
  });

  final String id;
  final Feeling feeling;
  final DateTime createdAt;
  final bool activityCompleted;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'feeling': feeling.name,
        'createdAt': createdAt.toIso8601String(),
        'activityCompleted': activityCompleted,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'] as String,
        feeling: Feeling.values.byName(json['feeling'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        activityCompleted: json['activityCompleted'] as bool? ?? false,
      );
}
