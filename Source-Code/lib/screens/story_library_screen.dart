import 'package:material_ui/material_ui.dart';

import '../data/story_catalog.dart';
import '../models/story_model.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';
import 'story_player_screen.dart';
import 'story_reader_screen.dart';

/// Searchable, filterable offline library of all branching stories (Prompt 19).
class StoryLibraryScreen extends StatefulWidget {
  const StoryLibraryScreen({super.key});

  @override
  State<StoryLibraryScreen> createState() => _StoryLibraryScreenState();
}

class _StoryLibraryScreenState extends State<StoryLibraryScreen> {
  String _category = 'All';
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_query != _search.text.trim().toLowerCase()) {
      setState(() => _query = _search.text.trim().toLowerCase());
    }
  }

  @override
  void dispose() {
    _search.removeListener(_onSearchChanged);
    _search.dispose();
    super.dispose();
  }

  List<StoryModel> _filtered() => storyCatalog.where((story) {
        final categoryMatch =
            _category == 'All' || story.category == _category;
        final textMatch = _query.isEmpty ||
            story.title.toLowerCase().contains(_query) ||
            story.category.toLowerCase().contains(_query) ||
            story.emotion.label.toLowerCase().contains(_query);
        return categoryMatch && textMatch;
      }).toList();

  void _openReader(BuildContext context, StoryModel story) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StoryReaderScreen(story: story),
      ),
    );
  }

  void _openPlayer(BuildContext context, StoryModel story) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StoryPlayerScreen(story: story),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = ProgressController.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;
    final stories = _filtered();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Story Library'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListenableBuilder(
              listenable: progress,
              builder: (context, _) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: TextField(
                      controller: _search,
                      decoration: InputDecoration(
                        hintText: 'Search stories or feelings',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          for (final category in storyCategories) ...[
                            ChoiceChip(
                              label: Text(category),
                              selected: category == _category,
                              onSelected: (_) =>
                                  setState(() => _category = category),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: stories.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'No stories match that search. Try another word!',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding:
                                const EdgeInsets.fromLTRB(20, 8, 20, 24),
                            itemCount: stories.length,
                            itemBuilder: (context, index) {
                              final story = stories[index];
                              final done = progress.snapshot.completedStories
                                  .contains(story.id);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: PremiumCard(
                                  color: story.emotion.softColor,
                                  reducedMotion: reducedMotion,
                                  onTap: () => _openReader(context, story),
                                  semanticLabel:
                                      '${story.title}, ${story.category}',
                                  child: Row(
                                    children: [
                                      EmotionCharacter(
                                        emotion: story.emotion,
                                        size: 62,
                                        reducedMotion: reducedMotion,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              story.title,
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${story.category} · '
                                              '${story.emotion.shortLabel}',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                            if (done)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 4),
                                                child: Text(
                                                  '⭐ Finished',
                                                  style: theme
                                                      .textTheme
                                                      .labelMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _openPlayer(context, story),
                                        tooltip: 'Animated player',
                                        icon: const Icon(
                                            Icons.play_circle_outline),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
