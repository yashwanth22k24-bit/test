import 'package:material_ui/material_ui.dart';

/// Four-item bottom navigation bar (wired in M1).
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const <NavigationDestination>[
        NavigationDestination(
          icon: Icon(Icons.palette_outlined),
          label: 'Feel',
        ),
        NavigationDestination(
          icon: Icon(Icons.auto_stories_outlined),
          label: 'Stories',
        ),
        NavigationDestination(
          icon: Icon(Icons.self_improvement_outlined),
          label: 'Calm',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          label: 'Parent',
        ),
      ],
    );
  }
}
