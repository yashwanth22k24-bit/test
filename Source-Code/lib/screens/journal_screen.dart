import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../providers/journal_controller.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';

const List<String> _prompts = <String>[
  'Today I felt? and what helped was?…',
  'One small thing that made me smile was?…',
  'When a big feeling showed up, I tried?…',
  'Something I am curious about is?…',
  'A kind thing I noticed today was?…',
  'Right now my body feels?…',
];

/// Private daily journal kept only on this device (Prompt 15).
/// No diagnoses, no accounts, no network uploads.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _note = TextEditingController();
  EmotionId _emotion = EmotionId.happiness;
  late final String _prompt =
      _prompts[DateTime.now().day % _prompts.length];
  bool _savedToday = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final entries = JournalController.of(context).entries;
    final today = DateTime.now();
    _savedToday = entries.any((entry) =>
        entry.createdAt.year == today.year &&
        entry.createdAt.month == today.month &&
        entry.createdAt.day == today.day);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final journal = JournalController.of(context);
    final progress = ProgressController.of(context);
    final text = _note.text.trim();
    if (text.isEmpty) return;
    await journal.addEntry(
      emotion: _emotion,
      prompt: _prompt,
      note: text,
    );
    if (!mounted) return;
    if (!_savedToday) {
      await progress.recordJournalEntry();
      if (!mounted) return;
      setState(() => _savedToday = true);
    }
    _note.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Journal entry saved on this device. ?')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final journal = JournalController.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Journal'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListenableBuilder(
              listenable: journal,
              builder: (context, _) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'A quiet place for your thoughts',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your words stay on this device. You can delete any '
                      'entry whenever you like.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    PremiumCard(
                      color: _emotion.softColor,
                      reducedMotion: reducedMotion,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              EmotionCharacter(
                                emotion: _emotion,
                                size: 62,
                                reducedMotion: reducedMotion,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _prompt,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'How did you feel?',
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final emotion in EmotionId.values)
                                ChoiceChip(
                                  avatar: Text(emotion.emoji),
                                  label: Text(emotion.shortLabel),
                                  selected: emotion == _emotion,
                                  showCheckmark: false,
                                  onSelected: (_) => setState(
                                      () => _emotion = emotion),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _note,
                            maxLength: 500,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: 'Write a few words (or draw instead!)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _save,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save my entry'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Saved entries (${journal.entries.length})',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (journal.entries.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            'No entries yet. Write one above whenever you '
                            'feel like it!',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      )
                    else
                      for (final entry in journal.entries) ...[
                        Card(
                          color: entry.emotion.softColor,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(entry.emotion.emoji,
                                        style: const TextStyle(fontSize: 24)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${entry.emotion.label} ? '
                                        '${_formatDate(entry.createdAt)}',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          journal.deleteEntry(entry.id),
                                      tooltip: 'Delete entry',
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(entry.prompt,
                                    style: theme.textTheme.labelMedium),
                                const SizedBox(height: 6),
                                Text(entry.note,
                                    style: theme.textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime time) =>
    '${time.year}-${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')} '
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';
