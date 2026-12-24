import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';
import '../widgets/feeling_bubble.dart';

/// Colour-picker home screen for the child (M2 adds mood logging).
class FeelScreen extends StatelessWidget {
  const FeelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text('ColorSense', style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                'How does your heart feel today?',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const Text('🎨', style: TextStyle(fontSize: 38)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Tap a colour to tell us how you feel, then explore a short story and a calm activity.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text('Pick your colour', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  for (final feeling in Feeling.values)
                    FeelingBubble(feeling: feeling),
                ],
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
