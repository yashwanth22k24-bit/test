import 'package:material_ui/material_ui.dart';

import '../data/weekly_summary.dart';
import '../models/feeling.dart';
import '../providers/mood_controller.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';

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
    final motion = MotionController.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([controller, motion]),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Appearance', style: theme.textTheme.titleMedium),
                  const SizedBox(width: 12),
                  for (final mode in ThemeMode.values) ...[
                    ChoiceChip(
                      label: Text(_label(mode)),
                      selected: themeMode == mode,
                      onSelected: onThemeModeChanged == null
                          ? null
                          : (_) => onThemeModeChanged!(mode),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reduced motion'),
                subtitle: const Text(
                  'Keeps animations still across stories, buddy and calm breathing.',
                ),
                value: motion.reducedMotion,
                onChanged: motion.setReducedMotion,
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 18),
              const _AdultGateSection(),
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

/// Simple grown-up check before showing parent/teacher guidance and
/// on-device data controls (Prompt 21). Not a security boundary — just a
/// friendly pause so children do not accidentally erase their own data.
class _AdultGateSection extends StatefulWidget {
  const _AdultGateSection();

  @override
  State<_AdultGateSection> createState() => _AdultGateSectionState();
}

class _AdultGateSectionState extends State<_AdultGateSection> {
  bool _unlocked = false;
  final TextEditingController _answer = TextEditingController();
  String? _error;

  static const int _a = 4;
  static const int _b = 3;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _askGate() async {
    _answer.clear();
    _error = null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('For grown-ups'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('A quick check before opening the adult guide:'),
            const SizedBox(height: 10),
            Text(
              'What is $_a + $_b?',
              style: Theme.of(dialogContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _answer,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Answer',
              ),
              onSubmitted: (_) => Navigator.of(dialogContext).pop(
                _answer.text.trim() == '${_a + _b}',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(
              _answer.text.trim() == '${_a + _b}',
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      setState(() => _unlocked = true);
    } else if (ok == false && _answer.text.trim().isNotEmpty) {
      setState(() => _error = 'That was not quite right. Try again!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = ProgressController.of(context);
    final mood = MoodController.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _unlocked
            ? ListenableBuilder(
                listenable: Listenable.merge([progress, mood]),
                builder: (context, _) {
                  final snapshot = progress.snapshot;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Parent & teacher guide',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'ColorSense helps children name feelings, try gentle '
                        'breathing and explore short stories. It is an '
                        'educational tool, not a diagnostic or clinical '
                        'assessment. If a child seems upset for a long time, '
                        'talk with a trusted adult or qualified professional.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'On this device: ${snapshot.stars} stars earned, '
                        '${snapshot.completedStories.length} stories finished, '
                        '${snapshot.calmCompletions} calm activities, '
                        '${mood.entries.length} check-ins.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No names, accounts, analytics or network uploads are '
                        'collected. Journal entries and paintings stay on this '
                        'device and can be deleted by the child at any time.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: mood.clearEntries,
                        icon: const Icon(Icons.delete_forever_outlined),
                        label: const Text('Erase check-in history'),
                      ),
                    ],
                  );
                },
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'For parents & teachers',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Open the adult guide for non-diagnostic guidance and '
                    'device-only data controls.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 6),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _askGate,
                    icon: const Icon(Icons.lock_open_outlined),
                    label: const Text('Open adult guide'),
                  ),
                ],
              ),
      ),
    );
  }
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
