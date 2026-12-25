import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../data/story_media.dart';
import '../data/story_media_manifest.dart';
import '../data/story_session.dart';
import '../models/story_model.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/celebration_overlay.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';
import '../widgets/story_animation_asset.dart';
import '../widgets/story_scene_visual.dart';

export '../data/story_media.dart' show StoryMediaStatus;

/// Resolves optional video and narration assets for a story.
class StoryMediaResolver {
  const StoryMediaResolver();

  StoryMediaStatus videoStatus(StoryModel story) =>
      story.hasVideo ? StoryMediaStatus.available : StoryMediaStatus.missing;

  StoryMediaStatus narrationStatus(StoryModel story) =>
      story.hasNarration ? StoryMediaStatus.available : StoryMediaStatus.missing;
}

/// Full-screen animated story player with real local MP4/narration support,
/// branching choices, synced subtitles and honest missing-media fallback.
///
/// When no valid local `.mp4` / audio file exists, the player never pretends a
/// Flutter animation is a video: it shows the animated cartoon scene and
/// readable story text instead.
class StoryPlayerScreen extends StatefulWidget {
  const StoryPlayerScreen({
    super.key,
    required this.story,
    this.mediaResolver = const StoryMediaResolver(),
    this.mediaController,
  });

  final StoryModel story;
  final StoryMediaResolver mediaResolver;
  final StoryMediaController? mediaController;

  @override
  State<StoryPlayerScreen> createState() => _StoryPlayerScreenState();
}

class _StoryPlayerScreenState extends State<StoryPlayerScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final StorySession _session = StorySession(widget.story);
  late final StoryMediaController _media =
      widget.mediaController ?? StoryMediaController();
  late final AnimationController _beatProgress = AnimationController(
    vsync: this,
    duration: _session.beat.duration,
  );

  bool _dependenciesReady = false;
  bool _reducedMotion = false;
  bool _playing = false;
  bool _subtitles = true;
  bool _completed = false;
  bool _showCelebration = false;
  bool _pausedByLifecycle = false;
  Timer? _narrationSyncTimer;
  String _mediaSignature = '';

  StoryBeat get _beat => _session.beat;
  bool get _ownsMedia => widget.mediaController == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _beatProgress.addStatusListener(_onProgressStatus);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _pauseForLifecycle();
      case AppLifecycleState.resumed:
        _resumeAfterLifecycle();
      case AppLifecycleState.inactive:
        break;
    }
  }

  /// Stops timers, animation and native players when Android backgrounds the
  /// app, without changing the child's explicit play/pause choice.
  void _pauseForLifecycle() {
    if (_pausedByLifecycle) return;
    _pausedByLifecycle = true;
    _narrationSyncTimer?.cancel();
    _beatProgress.stop();
    _media.pauseAll();
  }

  /// Restarts the current beat from its synced subtitle position on resume.
  void _resumeAfterLifecycle() {
    if (!_pausedByLifecycle) return;
    _pausedByLifecycle = false;
    if (!_playing || _session.isEnding || !mounted) return;
    _startBeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dependenciesReady) return;
    _dependenciesReady = true;
    _reducedMotion = MotionController.of(context).reducedMotion;
    _media.addListener(_onMediaChanged);
    final assets = StoryMediaManifest.forStory(widget.story.id);
    _media.load(
      widget.story,
      videoAsset: assets.videoAsset,
      narrationAsset: assets.narrationAsset,
    );
    _playing = !_reducedMotion;
    if (_playing) _startBeat();
  }

  void _onMediaChanged() {
    if (!mounted) return;
    final signature = [
      _media.videoStatus.name,
      _media.narrationStatus.name,
      _media.muted,
      _media.videoPlaying,
      _media.narrationPlaying,
      _media.videoPosition.inSeconds,
      _media.videoDuration?.inSeconds,
      _media.narrationPosition.inSeconds,
      _media.narrationDuration?.inSeconds,
    ].join('|');
    if (signature != _mediaSignature) {
      _mediaSignature = signature;
      setState(() {});
    }
  }

  void _onProgressStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    if (_media.narrationStatus == StoryMediaStatus.available) return;
    _advanceBeat();
  }

  void _advanceBeat() {
    if (_session.isEnding) {
      _finishStory();
      return;
    }
    if (_beat.choices.isNotEmpty) {
      // Stop here so the child can choose the next scene.
      _pause();
      return;
    }
    final next = _session.defaultNextBeatId;
    if (next == null) {
      _finishStory();
    } else {
      _goToBeat(next, autoPlay: _playing);
    }
  }

  ({Duration start, Duration end}) _narrationSegment() {
    final path = widget.story.path(
      endingId: _session.selectedChoice?.nextBeatId ?? 'end_a',
    );
    final totalSeconds = path.fold<double>(
      0,
      (sum, beat) => sum + beat.duration.inMilliseconds,
    );
    if (totalSeconds <= 0) {
      return (start: Duration.zero, end: Duration.zero);
    }
    final index = path.indexWhere((beat) => beat.id == _session.beatId);
    final before = path
        .take(index < 0 ? 0 : index)
        .fold<double>(0, (sum, beat) => sum + beat.duration.inMilliseconds);
    final currentMs = _beat.duration.inMilliseconds;
    final total = _media.narrationDuration ?? Duration.zero;
    return (
      start: total * (before / totalSeconds),
      end: total * ((before + currentMs) / totalSeconds),
    );
  }

  void _startBeat() {
    _narrationSyncTimer?.cancel();
    _beatProgress.duration = _beat.duration;
    final hasNarration =
        _media.narrationStatus == StoryMediaStatus.available &&
        _media.narrationDuration != null &&
        _media.narrationDuration! > Duration.zero;

    if (hasNarration) {
      final segment = _narrationSegment();
      _media.seekNarration(segment.start);
      if (_playing) _media.playNarration();
      _beatProgress.value = 0;
      _narrationSyncTimer = Timer.periodic(const Duration(milliseconds: 150), (
        _,
      ) {
        if (!mounted || !_playing) return;
        final pos = _media.narrationPosition;
        final span = segment.end - segment.start;
        if (span <= Duration.zero) {
          _advanceBeat();
          return;
        }
        final ratio =
            ((pos - segment.start).inMilliseconds / span.inMilliseconds).clamp(
              0.0,
              1.0,
            );
        _beatProgress.value = ratio;
        if (pos >= segment.end) _advanceBeat();
      });
    } else {
      _beatProgress.forward(from: 0);
    }

    if (_media.videoStatus == StoryMediaStatus.available &&
        _media.videoDuration != null) {
      final path = widget.story.path(
        endingId: _session.selectedChoice?.nextBeatId ?? 'end_a',
      );
      final totalMs = path.fold<double>(
        0,
        (sum, beat) => sum + beat.duration.inMilliseconds,
      );
      final index = path.indexWhere((beat) => beat.id == _session.beatId);
      final before = path
          .take(index < 0 ? 0 : index)
          .fold<double>(0, (sum, beat) => sum + beat.duration.inMilliseconds);
      final videoDuration = _media.videoDuration!;
      _media.seekVideo(videoDuration * (before / totalMs));
      if (_playing) _media.playVideo();
    }
  }

  void _pause() {
    _pausedByLifecycle = false;
    _narrationSyncTimer?.cancel();
    _beatProgress.stop();
    _media.pauseAll();
    if (mounted) setState(() => _playing = false);
  }

  void _goToBeat(String id, {bool autoPlay = false, bool keepOutcome = false}) {
    _narrationSyncTimer?.cancel();
    if (!keepOutcome) {
      _session.goTo(id);
    } else {
      _session.beatId = id;
    }
    setState(() {
      _playing = autoPlay && !_reducedMotion;
    });
    if (_playing) {
      _startBeat();
    } else {
      _beatProgress.stop();
      _beatProgress.value = 0;
    }
  }

  void _choose(StoryChoice choice) {
    final ended = _session.choose(choice);
    _goToBeat(
      choice.nextBeatId,
      autoPlay: !ended && !_reducedMotion,
      keepOutcome: true,
    );
    if (ended) _finishStory();
  }

  void _togglePlay() {
    if (_playing) {
      _pause();
      return;
    }
    if (_session.isEnding) {
      _restart();
      return;
    }
    setState(() => _playing = true);
    _startBeat();
  }

  void _restart() {
    _completed = false;
    _showCelebration = false;
    _session.restart();
    _goToBeat(widget.story.startBeatId, autoPlay: !_reducedMotion);
  }

  Future<void> _finishStory() async {
    if (_completed) return;
    _completed = true;
    _narrationSyncTimer?.cancel();
    _beatProgress.stop();
    final scope = context.dependOnInheritedWidgetOfExactType<ProgressScope>();
    await scope?.notifier?.completeStory(widget.story.id);
    if (!mounted) return;
    setState(() => _playing = false);
    if (!_reducedMotion) {
      setState(() => _showCelebration = true);
    }
  }

  String _formatTime(Duration value) {
    final minutes = value.inMinutes;
    final seconds = (value.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _narrationSyncTimer?.cancel();
    _beatProgress.removeStatusListener(_onProgressStatus);
    _beatProgress.dispose();
    _media.removeListener(_onMediaChanged);
    if (_ownsMedia) {
      _media.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final beat = _beat;
    final videoAvailable =
        _media.videoStatus == StoryMediaStatus.available &&
        _media.video != null;
    final narrationAvailable =
        _media.narrationStatus == StoryMediaStatus.available;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.story.title),
        leading: const BackButton(),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (videoAvailable) ...[
                        _VideoPlaybackPane(
                          media: _media,
                          formatTime: _formatTime,
                          onFullscreen: _openFullscreen,
                        ),
                      ] else ...[
                        _MediaStatusNotice(
                          icon: Icons.movie_outlined,
                          title: _media.videoStatus == StoryMediaStatus.loading
                              ? 'Loading video'
                              : _media.videoStatus == StoryMediaStatus.error
                                  ? 'Video file missing or unreadable'
                                  : 'Video file missing',
                          detail: _media.videoStatus == StoryMediaStatus.loading
                              ? 'Checking for a local MP4 file…'
                              : _media.videoError ??
                                  'No MP4 is bundled yet. Showing the animated '
                                      'character scene instead.',
                        ),
                        const SizedBox(height: 12),
                        StoryAnimationAsset(
                          entry: StoryMediaManifest.forStory(widget.story.id),
                          playing: _playing,
                          reducedMotion: _reducedMotion,
                          fallback: StorySceneVisual(
                            emotion: widget.story.emotion,
                            beatId: beat.id,
                            emoji: beat.emoji,
                            playing: _playing,
                            reducedMotion: _reducedMotion,
                            characterMood: _playing
                                ? CharacterMood.talking
                                : CharacterMood.expressive,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _MediaStatusNotice(
                        icon: narrationAvailable
                            ? Icons.volume_up_outlined
                            : Icons.volume_off_outlined,
                        title: narrationAvailable
                            ? 'Narration ready'
                            : _media.narrationStatus == StoryMediaStatus.error
                                ? 'Narration audio unreadable'
                                : 'Narration audio missing',
                        detail: narrationAvailable
                            ? 'Voice narration is synced with the subtitles.'
                            : _media.narrationError ??
                                'No voice recording is bundled yet. Follow the '
                                    'subtitles below.',
                      ),
                      const SizedBox(height: 18),
                      AnimatedBuilder(
                        animation: _beatProgress,
                        builder: (context, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: _beatProgress.value,
                                minHeight: 8,
                                color: widget.story.emotion.color,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Text(
                                  'Subtitle ${_session.stepIndex + 1} of 3',
                                  style: theme.textTheme.labelLarge,
                                ),
                                const Spacer(),
                                Text(
                                  narrationAvailable ? 'Narrated' : 'Text only',
                                  style: theme.textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_subtitles) ...[
                        const SizedBox(height: 10),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                Text(
                                  beat.title,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  beat.subtitle,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (_session.outcome != null) ...[
                        const SizedBox(height: 10),
                        Card(
                          color: widget.story.emotion.softColor,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              'You chose: ${_session.chosenLabel}\n'
                              '${_session.outcome}',
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: _togglePlay,
                            icon: Icon(
                              _playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              _playing
                                  ? 'Pause'
                                  : _session.isEnding
                                      ? 'Replay story'
                                      : 'Play subtitles',
                            ),
                          ),
                          if (_beat.choices.isEmpty && !_session.isEnding)
                            OutlinedButton.icon(
                              onPressed: () => _goToBeat(
                                _session.defaultNextBeatId ??
                                    widget.story.startBeatId,
                                autoPlay: _playing,
                              ),
                              icon: const Icon(Icons.skip_next_rounded),
                              label: const Text('Next subtitle'),
                            ),
                          IconButton.outlined(
                            onPressed: narrationAvailable
                                ? _media.toggleMute
                                : null,
                            tooltip: _media.muted ? 'Unmute' : 'Mute',
                            icon: Icon(
                              _media.muted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                            ),
                          ),
                          if (narrationAvailable)
                            IconButton.outlined(
                              onPressed: _media.replayNarration,
                              tooltip: 'Replay narration',
                              icon: const Icon(Icons.replay_rounded),
                            ),
                          TextButton.icon(
                            onPressed: () =>
                                setState(() => _subtitles = !_subtitles),
                            icon: Icon(
                              _subtitles
                                  ? Icons.closed_caption
                                  : Icons.closed_caption_disabled,
                            ),
                            label: Text(
                              _subtitles
                                  ? 'Hide subtitles'
                                  : 'Show subtitles',
                            ),
                          ),
                        ],
                      ),
                      if (_beat.choices.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(
                          'What would you like to do?',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final choice in _beat.choices) ...[
                          PremiumCard(
                            onTap: () => _choose(choice),
                            reducedMotion: _reducedMotion,
                            semanticLabel: choice.label,
                            child: Row(
                              children: [
                                const Icon(Icons.touch_app_outlined),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    choice.label,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                      if (_session.isEnding) ...[
                        const SizedBox(height: 14),
                        Card(
                          color: widget.story.emotion.softColor,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Story complete! +2 stars',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (beat.learningPoint != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'What we learned: ${beat.learningPoint}',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Text(
                                  'Gentle idea: ${widget.story.copingTip}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _restart,
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('Replay story'),
                        ),
                      ],
                      if (_reducedMotion)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Reduced motion is on: scenes change gently without '
                            'bouncing or sliding.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_showCelebration)
            CelebrationOverlay(
              message: 'You finished the story! ⭐',
              reducedMotion: _reducedMotion,
              onDone: () {
                if (mounted) setState(() => _showCelebration = false);
              },
            ),
        ],
      ),
    );
  }

  void _openFullscreen() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _FullscreenVideoPage(
          media: _media,
          formatTime: _formatTime,
        ),
      ),
    );
  }
}

class _VideoPlaybackPane extends StatelessWidget {
  const _VideoPlaybackPane({
    required this.media,
    required this.formatTime,
    required this.onFullscreen,
  });

  final StoryMediaController media;
  final String Function(Duration) formatTime;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    final controller = media.video;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    final duration = media.videoDuration ?? controller.value.duration;
    final aspect = controller.value.aspectRatio.clamp(0.8, 2.4);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: aspect,
            child: VideoPlayer(controller),
          ),
          Slider(
            value: media.videoPosition.inSeconds.toDouble(),
            max: duration.inSeconds > 0 ? duration.inSeconds.toDouble() : 1,
            onChanged: (value) =>
                media.seekVideo(Duration(seconds: value.toInt())),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 8, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: media.videoPlaying
                      ? media.pauseVideo
                      : media.playVideo,
                  tooltip: media.videoPlaying ? 'Pause video' : 'Play video',
                  icon: Icon(
                    media.videoPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                ),
                IconButton(
                  onPressed: media.replayVideo,
                  tooltip: 'Replay video',
                  icon: const Icon(Icons.replay_rounded),
                ),
                Text(
                  '${formatTime(media.videoPosition)} / ${formatTime(duration)}',
                ),
                const Spacer(),
                IconButton(
                  onPressed: onFullscreen,
                  tooltip: 'Fullscreen video',
                  icon: const Icon(Icons.fullscreen_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FullscreenVideoPage extends StatelessWidget {
  const _FullscreenVideoPage({
    required this.media,
    required this.formatTime,
  });

  final StoryMediaController media;
  final String Function(Duration) formatTime;

  @override
  Widget build(BuildContext context) {
    final controller = media.video;
    final duration = media.videoDuration ?? controller?.value.duration;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Fullscreen story video'),
      ),
      body: SafeArea(
        child: controller == null || !controller.value.isInitialized
            ? const Center(
                child: Text(
                  'Video file is unavailable.',
                  style: TextStyle(color: Colors.white),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: controller.value.aspectRatio,
                        child: VideoPlayer(controller),
                      ),
                    ),
                  ),
                  if (duration != null)
                    Slider(
                      value: media.videoPosition.inSeconds.toDouble(),
                      max: duration.inSeconds > 0
                          ? duration.inSeconds.toDouble()
                          : 1,
                      onChanged: (value) =>
                          media.seekVideo(Duration(seconds: value.toInt())),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        color: Colors.white,
                        onPressed: media.videoPlaying
                            ? media.pauseVideo
                            : media.playVideo,
                        icon: Icon(
                          media.videoPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                      IconButton(
                        color: Colors.white,
                        onPressed: media.replayVideo,
                        icon: const Icon(Icons.replay_rounded),
                      ),
                      Text(
                        '${formatTime(media.videoPosition)} / ${formatTime(duration ?? Duration.zero)}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      IconButton(
                        color: Colors.white,
                        onPressed: media.toggleMute,
                        icon: Icon(
                          media.muted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _MediaStatusNotice extends StatelessWidget {
  const _MediaStatusNotice({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(detail, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
