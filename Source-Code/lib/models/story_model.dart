import '../models/emotion.dart';

/// A decision a child can make during an interactive story.
class StoryChoice {
  const StoryChoice({
    required this.id,
    required this.label,
    required this.outcome,
    required this.nextBeatId,
  });

  final String id;
  final String label;
  final String outcome;
  final String nextBeatId;
}

/// One beat of an interactive story: visible text, subtitle and optional choice.
class StoryBeat {
  const StoryBeat({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    this.choices = const <StoryChoice>[],
    this.learningPoint,
    this.isEnding = false,
    this.duration = const Duration(seconds: 6),
    this.speaker = 'narrator',
  });

  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final List<StoryChoice> choices;
  final String? learningPoint;
  final bool isEnding;
  final Duration duration;

  /// 'narrator' or a character key; used to drive talking animation.
  final String speaker;
}

/// Expanded offline story used by the interactive reader, player and library.
/// [videoAsset] and [audioAsset] are null in the asset-free baseline; the
/// player reports this honestly instead of pretending animations are videos.
class StoryModel {
  const StoryModel({
    required this.id,
    required this.title,
    required this.emotion,
    required this.category,
    required this.learningPoint,
    required this.copingTip,
    required this.beats,
    this.startBeatId = 'start',
    this.videoAsset,
    this.audioAsset,
    this.durationSeconds = 45,
  });

  final String id;
  final String title;
  final EmotionId emotion;
  final String category;
  final String learningPoint;
  final String copingTip;
  final Map<String, StoryBeat> beats;
  final String startBeatId;
  final String? videoAsset;
  final String? audioAsset;
  final int durationSeconds;

  bool get hasVideo => videoAsset != null;
  bool get hasNarration => audioAsset != null;

  StoryBeat beat(String id) => beats[id] ?? beats[startBeatId]!;

  /// Ordered beats following the selected/default path for timeline playback.
  List<StoryBeat> path({String endingId = 'end_a'}) {
    final out = <StoryBeat>[];
    out.add(beat(startBeatId));
    final middle = beats['middle'];
    if (middle != null && middle.id != startBeatId) out.add(middle);
    final end = beats[endingId] ?? beats['end_a'] ?? beats.values.last;
    if (end.id != out.last.id) out.add(end);
    return out;
  }
}
