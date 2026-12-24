import 'package:material_ui/material_ui.dart';

import '../data/weekly_summary.dart';
import '../models/feeling.dart';
import '../providers/mood_controller.dart';

/// Weekly emotional-pattern summary and settings for parents.
class ParentScreen extends StatelessWidget {
  const ParentScreen({
    super.key,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = MoodController.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final summary = WeeklySummary.fromEntries(controller.entries);
        final maxCount = summary.counts.values.isEmpty
            ? 1
            : summary.counts.values.reduce((a, b) => a > b ? a : b);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Parent View',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Last 7 days · saved only on this device',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly pattern',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _StatTile(
                            label: 'Check-ins',
                            value: '${summary.total}',
                            icon: Icons.palette_outlined,
                          ),
                          const SizedBox(width: 12),
                          _StatTile(
                            label: 'Calm done',
                            value: '${(summary.completionRate * 100).round()}%',
                            icon: Icons.self_improvement_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(summary.insight, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Feeling breakdown',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      for (final feeling in Feeling.values) ...[
                        Row(
                          children: [
                            Text(
                              feeling.emoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 78,
                              child: Text(
                                feeling.label,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: maxCount == 0
                                      ? 0
                                      : (summary.counts[feeling] ?? 0) /
                                            maxCount,
                                  minHeight: 12,
                                  backgroundColor: feeling.color.withValues(
                                    alpha: 0.14,
                                  ),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    feeling.color,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 24,
                              child: Text(
                                '${summary.counts[feeling] ?? 0}',
                                textAlign: TextAlign.end,
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appearance',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final mode in ThemeMode.values)
                            ChoiceChip(
                              label: Text(_label(mode)),
                              selected: themeMode == mode,
                              onSelected: onThemeModeChanged == null
                                  ? null
                                  : (_) => onThemeModeChanged!(mode),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: controller.loadSampleWeek,
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('Load sample week'),
                  ),
                  TextButton.icon(
                    onPressed: controller.clearEntries,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Clear data'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _label(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.35,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
