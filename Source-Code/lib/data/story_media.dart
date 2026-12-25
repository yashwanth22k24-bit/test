import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../models/story_model.dart';

/// Honest status of an optional story media file.
enum StoryMediaStatus { missing, loading, available, error }

/// Manages real local MP4 video and local narration audio for a story.
/// Missing, undecodable or unavailable files report [StoryMediaStatus.error]
/// or [StoryMediaStatus.missing] — nothing is simulated or faked.
class StoryMediaController extends ChangeNotifier {
  StoryMediaController({
    this.videoFilePath,
    this.narrationFilePath,
    this.enabled = true,
  });

  /// Optional local file overrides for real MP4/audio on-device.
  final String? videoFilePath;
  final String? narrationFilePath;
  final bool enabled;

  VideoPlayerController? _video;
  AudioPlayer? _audio;
  StreamSubscription<void>? _narrationComplete;
  StreamSubscription<Duration>? _narrationDurationSub;
  StreamSubscription<Duration>? _narrationPositionSub;
  String? _narrationAsset;
  bool _narrationIsFile = false;
  bool _disposed = false;
  static bool? _audioPluginAvailable;

  StoryMediaStatus videoStatus = StoryMediaStatus.missing;
  StoryMediaStatus narrationStatus = StoryMediaStatus.missing;
  String? videoError;
  String? narrationError;
  bool muted = false;
  bool videoPlaying = false;
  bool narrationPlaying = false;
  Duration videoPosition = Duration.zero;
  Duration? videoDuration;
  Duration narrationPosition = Duration.zero;
  Duration? narrationDuration;

  VideoPlayerController? get video => _video;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load(
    StoryModel story, {
    String? videoAsset,
    String? narrationAsset,
  }) async {
    await _clear();
    if (!enabled) return;

    final videoSource = videoFilePath ?? videoAsset ?? story.videoAsset;
    final audioSource = narrationFilePath ?? narrationAsset ?? story.audioAsset;

    if (videoSource != null && videoSource.isNotEmpty) {
      await _initVideo(videoSource);
    }
    if (audioSource != null && audioSource.isNotEmpty) {
      await _initNarration(audioSource);
    }
  }

  Future<void> _initVideo(String source) async {
    videoStatus = StoryMediaStatus.loading;
    _notify();
    try {
      final controller = videoFilePath != null
          ? VideoPlayerController.file(File(source))
          : VideoPlayerController.asset(source);
      await controller.initialize().timeout(const Duration(seconds: 12));
      if (!controller.value.isInitialized ||
          controller.value.duration <= Duration.zero) {
        await controller.dispose();
        videoStatus = StoryMediaStatus.error;
        videoError = 'This video file could not be read.';
        _notify();
        return;
      }
      _video = controller;
      if (muted) {
        await controller.setVolume(0);
      }
      controller.addListener(_onVideoTick);
      videoPosition = controller.value.position;
      videoDuration = controller.value.duration;
      videoStatus = StoryMediaStatus.available;
      _notify();
    } catch (error) {
      videoStatus = StoryMediaStatus.error;
      videoError = 'This video file is missing or could not be played.';
      _notify();
    }
  }

  /// Probes audioplayers' global platform channel once before creating a
  /// player. In environments without the native/web plugin (such as widget
  /// tests), initializing AudioPlayer directly causes uncaught async plugin
  /// errors; reporting an honest fallback avoids that entirely.
  static Future<bool> _hasAudioPlugin() async {
    final cached = _audioPluginAvailable;
    if (cached != null) return cached;
    try {
      await const MethodChannel('xyz.luan/audioplayers.global')
          .invokeMethod<void>('init');
      _audioPluginAvailable = true;
    } on MissingPluginException {
      _audioPluginAvailable = false;
    } catch (_) {
      _audioPluginAvailable = false;
    }
    return _audioPluginAvailable!;
  }

  Future<void> _initNarration(String source) async {
    narrationStatus = StoryMediaStatus.loading;
    _notify();
    var failed = !await _hasAudioPlugin();
    if (!failed) {
      // audioplayers initialises its platform scope in a fire-and-forget future;
      // capture any uncaught plugin error so missing audio never crashes the app.
      await runZonedGuarded(
        () async {
          try {
            final player = AudioPlayer();
            _audio = player;
            _narrationAsset = source;
            _narrationIsFile = narrationFilePath != null;
            await (narrationFilePath != null
                    ? player.setSource(DeviceFileSource(source))
                    : player.setSource(AssetSource(source)))
                .timeout(const Duration(seconds: 8));
            _narrationComplete = player.onPlayerComplete.listen((_) {
              narrationPlaying = false;
              narrationPosition = narrationDuration ?? Duration.zero;
              _notify();
            });
            _narrationDurationSub = player.onDurationChanged.listen((duration) {
              narrationDuration = duration;
              _notify();
            });
            _narrationPositionSub = player.onPositionChanged.listen((position) {
              narrationPosition = position;
              _notify();
            });
            narrationStatus = StoryMediaStatus.available;
            _notify();
          } catch (_) {
            failed = true;
          }
        },
        (error, stack) => failed = true,
      );
    }
    if (failed || narrationStatus == StoryMediaStatus.loading) {
      await _clearAudioOnly();
      narrationStatus = StoryMediaStatus.error;
      narrationError = 'This narration file is missing or could not be played.';
      _notify();
    }
  }

  Future<void> _clearAudioOnly() async {
    await _narrationComplete?.cancel();
    _narrationComplete = null;
    await _narrationDurationSub?.cancel();
    _narrationDurationSub = null;
    await _narrationPositionSub?.cancel();
    _narrationPositionSub = null;
    try {
      await _audio?.dispose();
    } catch (_) {
      // Ignore partial plugin initialization errors.
    }
    _audio = null;
    _narrationAsset = null;
    narrationPlaying = false;
    narrationPosition = Duration.zero;
    narrationDuration = null;
  }

  void _onVideoTick() {
    final controller = _video;
    if (controller == null) return;
    videoPosition = controller.value.position;
    videoDuration = controller.value.duration;
    videoPlaying = controller.value.isPlaying;
    _notify();
  }

  Future<void> playVideo() async {
    final controller = _video;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.play();
      videoPlaying = true;
      _notify();
    } catch (_) {
      videoStatus = StoryMediaStatus.error;
      videoError = 'This video file could not be played.';
      _notify();
    }
  }

  Future<void> pauseVideo() async {
    final controller = _video;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.pause();
      videoPlaying = false;
    } catch (_) {
      videoStatus = StoryMediaStatus.error;
      videoError = 'This video file could not be paused.';
    }
    _notify();
  }

  Future<void> replayVideo() async {
    final controller = _video;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      await controller.seekTo(Duration.zero);
      await controller.play();
      videoPlaying = true;
    } catch (_) {
      videoStatus = StoryMediaStatus.error;
      videoError = 'This video file could not be replayed.';
    }
    _notify();
  }

  Future<void> seekVideo(Duration position) async {
    final controller = _video;
    if (controller == null || !controller.value.isInitialized) return;
    final duration = controller.value.duration;
    final target = position < Duration.zero
        ? Duration.zero
        : position > duration
            ? duration
            : position;
    try {
      await controller.seekTo(target);
      videoPosition = target;
    } catch (_) {
      videoStatus = StoryMediaStatus.error;
      videoError = 'This video file could not be scrubbed.';
    }
    _notify();
  }

  Future<void> toggleMute() async {
    muted = !muted;
    try {
      await _video?.setVolume(muted ? 0 : 1);
    } catch (_) {}
    try {
      await _audio?.setVolume(muted ? 0 : 1);
    } catch (_) {}
    _notify();
  }

  Future<void> playNarration() async {
    final player = _audio;
    if (player == null || narrationStatus != StoryMediaStatus.available) return;
    try {
      await player.setVolume(muted ? 0 : 1);
      await player.resume();
      narrationPlaying = true;
      _notify();
    } catch (_) {
      narrationStatus = StoryMediaStatus.error;
      narrationError = 'Narration could not be played.';
      _notify();
    }
  }

  Future<void> replayNarration() async {
    final player = _audio;
    if (player == null || narrationStatus != StoryMediaStatus.available) return;
    try {
      final source = _narrationAsset;
      if (source == null) return;
      await player.stop();
      await player.setVolume(muted ? 0 : 1);
      await player.play(
        _narrationIsFile ? DeviceFileSource(source) : AssetSource(source),
      );
      narrationPlaying = true;
      _notify();
    } catch (_) {
      narrationStatus = StoryMediaStatus.error;
      narrationError = 'Narration could not be replayed.';
      _notify();
    }
  }

  Future<void> seekNarration(Duration position) async {
    final player = _audio;
    if (player == null || narrationStatus != StoryMediaStatus.available) return;
    final max = narrationDuration;
    final target = max != null && position > max ? max : position;
    try {
      await player.seek(target);
      narrationPosition = target;
    } catch (_) {
      narrationStatus = StoryMediaStatus.error;
      narrationError = 'Narration could not be seeked.';
    }
    _notify();
  }

  Future<void> pauseNarration() async {
    final player = _audio;
    if (player == null) return;
    try {
      await player.pause();
      narrationPlaying = false;
    } catch (_) {
      narrationStatus = StoryMediaStatus.error;
      narrationError = 'Narration could not be paused.';
    }
    _notify();
  }

  /// Pauses both video and narration when the app enters the background.
  Future<void> pauseAll() async {
    await Future.wait<void>(<Future<void>>[
      pauseVideo(),
      pauseNarration(),
    ]);
  }

  /// Resumes only the streams that were active before backgrounding.
  Future<void> resumeAll({
    bool video = false,
    bool narration = false,
  }) async {
    final futures = <Future<void>>[];
    if (video) futures.add(playVideo());
    if (narration) futures.add(playNarration());
    await Future.wait<void>(futures);
  }

  Future<void> _clear() async {
    videoStatus = StoryMediaStatus.missing;
    narrationStatus = StoryMediaStatus.missing;
    videoError = null;
    narrationError = null;
    videoPlaying = false;
    narrationPlaying = false;
    videoPosition = Duration.zero;
    videoDuration = null;
    narrationPosition = Duration.zero;
    narrationDuration = null;
    _narrationAsset = null;
    _narrationIsFile = false;

    await _narrationComplete?.cancel();
    _narrationComplete = null;
    await _narrationDurationSub?.cancel();
    _narrationDurationSub = null;
    await _narrationPositionSub?.cancel();
    _narrationPositionSub = null;
    try {
      await _audio?.dispose();
    } catch (_) {
      // Ignore partial plugin initialization errors.
    }
    _audio = null;
    try {
      await _video?.dispose();
    } catch (_) {
      // Ignore partial controller initialization errors.
    }
    _video = null;
    _notify();
  }

  @override
  Future<void> dispose() async {
    await _clear();
    _disposed = true;
    super.dispose();
  }
}
