import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';
import '../providers/mood_controller.dart';
import '../screens/calm_screen.dart';
import '../screens/feel_screen.dart';
import '../screens/parent_screen.dart';
import '../screens/story_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav.dart';

/// Root widget for ColorSense: owns offline mood state, theme mode and navigation.
class ColorSenseApp extends StatefulWidget {
  const ColorSenseApp({super.key, this.controller});

  final MoodController? controller;

  @override
  State<ColorSenseApp> createState() => _ColorSenseAppState();
}

class _ColorSenseAppState extends State<ColorSenseApp> {
  late final MoodController _controller = widget.controller ?? MoodController();
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _controller.load();
    _loadThemeMode();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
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

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      FeelScreen(
        onOpenStory: _openStories,
        onFeelingPicked: (feeling) => setState(() => _feeling = feeling),
      ),
      StoryScreen(
        feeling: _feeling,
        onFeelingChanged: (feeling) => setState(() => _feeling = feeling),
        onOpenCalm: _openCalm,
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
