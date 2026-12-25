import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';
import '../providers/journal_controller.dart';
import '../providers/motion_controller.dart';
import '../providers/mood_controller.dart';
import '../providers/painting_controller.dart';
import '../providers/progress_controller.dart';
import '../screens/buddy_screen.dart';
import '../screens/calm_screen.dart';
import '../screens/customization_screen.dart';
import '../screens/feel_screen.dart';
import '../screens/games_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/painting_studio_screen.dart';
import '../screens/parent_screen.dart';
import '../screens/rewards_screen.dart';
import '../screens/story_library_screen.dart';
import '../screens/story_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav.dart';

/// Root widget for ColorSense: owns offline mood state, progress, motion
/// preference, theme mode and navigation.
class ColorSenseApp extends StatefulWidget {
  const ColorSenseApp({
    super.key,
    this.controller,
    this.progressController,
    this.motionController,
    this.journalController,
    this.paintingController,
  });

  final MoodController? controller;
  final ProgressController? progressController;
  final MotionController? motionController;
  final JournalController? journalController;
  final PaintingController? paintingController;

  @override
  State<ColorSenseApp> createState() => _ColorSenseAppState();
}

class _ColorSenseAppState extends State<ColorSenseApp> {
  late final MoodController _controller = widget.controller ?? MoodController();
  late final ProgressController _progress =
      widget.progressController ?? ProgressController();
  late final MotionController _motion =
      widget.motionController ?? MotionController();
  late final JournalController _journal =
      widget.journalController ?? JournalController();
  late final PaintingController _paintings =
      widget.paintingController ?? PaintingController();
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _controller.load();
    _progress.load();
    _motion.load(
      platformReducedMotion:
          WidgetsBinding.instance.platformDispatcher.accessibilityFeatures
              .disableAnimations,
    );
    _journal.load();
    _paintings.load();
    _loadThemeMode();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    if (widget.progressController == null) {
      _progress.dispose();
    }
    if (widget.motionController == null) {
      _motion.dispose();
    }
    if (widget.journalController == null) {
      _journal.dispose();
    }
    if (widget.paintingController == null) {
      _paintings.dispose();
    }
    super.dispose();
  }

  Future<void> _loadThemeMode() async {
    try {
      final saved = await _controller.loadThemeIndex();
      if (!mounted || saved == null) return;
      final mode = saved >= 0 && saved < ThemeMode.values.length
          ? ThemeMode.values[saved]
          : ThemeMode.system;
      setState(() => _themeMode = mode);
    } catch (_) {
      // Keep system theme when preferences are unavailable.
    }
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    _controller.saveThemeIndex(mode.index);
  }

  @override
  Widget build(BuildContext context) {
    return MoodScope(
      controller: _controller,
      child: ProgressScope(
        controller: _progress,
        child: MotionScope(
          controller: _motion,
          child: JournalScope(
            controller: _journal,
            child: PaintingScope(
              controller: _paintings,
              child: MaterialApp(
                title: 'ColorSense',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: _themeMode,
                home: ColorSenseShell(
                  themeMode: _themeMode,
                  onThemeModeChanged: _setThemeMode,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom-navigation shell hosting the four child and parent screens.
class ColorSenseShell extends StatefulWidget {
  const ColorSenseShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ColorSenseShell> createState() => _ColorSenseShellState();
}

class _ColorSenseShellState extends State<ColorSenseShell> {
  int _index = 0;
  Feeling _feeling = Feeling.joy;

  void _openStories() => setState(() => _index = 1);
  void _openCalm() => setState(() => _index = 2);

  void _openLibrary() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const StoryLibraryScreen(),
      ),
    );
  }

  void _openBuddy() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BuddyScreen(
          onOpenStory: _openLibrary,
          onOpenCalm: _openCalm,
          onOpenGames: _openGames,
          onOpenJournal: _openJournal,
          onOpenPainting: _openPainting,
        ),
      ),
    );
  }

  void _openGames() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const GamesScreen(),
      ),
    );
  }

  void _openJournal() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const JournalScreen(),
      ),
    );
  }

  void _openPainting() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PaintingStudioScreen(),
      ),
    );
  }

  void _openRewards() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RewardsScreen(onOpenCustomize: _openCustomization),
      ),
    );
  }

  void _openCustomization() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const CustomizationScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      FeelScreen(
        onOpenStory: _openStories,
        onFeelingPicked: (feeling) => setState(() => _feeling = feeling),
        onOpenCalm: _openCalm,
        onOpenLibrary: _openLibrary,
        onOpenBuddy: _openBuddy,
        onOpenGames: _openGames,
        onOpenJournal: _openJournal,
        onOpenPainting: _openPainting,
        onOpenRewards: _openRewards,
      ),
      StoryScreen(
        feeling: _feeling,
        onFeelingChanged: (feeling) => setState(() => _feeling = feeling),
        onOpenCalm: _openCalm,
        onOpenLibrary: _openLibrary,
      ),
      CalmScreen(feeling: _feeling),
      ParentScreen(
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
      ),
    ];

    return ListenableBuilder(
      listenable: MoodController.of(context),
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: screens[_index],
              ),
            ),
          ),
          bottomNavigationBar: BottomNav(
            currentIndex: _index,
            onDestinationSelected: (index) => setState(() => _index = index),
          ),
        );
      },
    );
  }
}
