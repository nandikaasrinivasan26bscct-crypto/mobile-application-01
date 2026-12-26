import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import '../progress/progress_repository.dart';
import 'content_repository.dart';
import 'models.dart';
import 'story_reader_screen.dart';
import 'quiz_screen.dart';

class StoryLibraryScreen extends StatefulWidget {
  const StoryLibraryScreen({super.key});

  @override
  State<StoryLibraryScreen> createState() => _StoryLibraryScreenState();
}

class _StoryLibraryScreenState extends State<StoryLibraryScreen> {
  final _repository = ContentRepository();
  final _progress = ProgressRepository();
  late Future<(List<Story>, ProgressSnapshot)> _library;
  int _revision = -1;

  @override
  void initState() {
    super.initState();
    _library = _loadLibrary();
  }

  Future<(List<Story>, ProgressSnapshot)> _loadLibrary() async {
    final stories = await _repository.loadStories();
    final progress = await _progress.load();
    return (stories, progress);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: ProgressRepository.revision,
        builder: (context, revision, _) {
          if (_revision != revision) {
            _revision = revision;
            _library = _loadLibrary();
          }
          return FutureBuilder<(List<Story>, ProgressSnapshot)>(
            future: _library,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _LibraryState(
                  icon: Icons.cloud_off,
                  title: 'Stories are not available',
                  message:
                      'The bundled stories could not be loaded. Try again.',
                  actionLabel: 'Try again',
                  onAction: () => setState(() {}),
                );
              }
              final stories = snapshot.data!.$1;
              final completed = snapshot.data!.$2.completedStoryIds;
              if (stories.isEmpty) {
                return const _LibraryState(
                  icon: Icons.menu_book_outlined,
                  title: 'No stories yet',
                  message: 'There are no learning stories available offline.',
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth >= 900
                      ? 3
                      : constraints.maxWidth >= 600
                      ? 2
                      : 1;
                  return CustomScrollView(
                    slivers: [
                      const SliverPadding(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                        sliver: SliverToBoxAdapter(
                          child: SafetyHeader(
                            title: 'Stories and quizzes',
                            subtitle: 'Read, learn and practise.',
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final story = stories[index];
                            return _StoryCard(
                              story: story,
                              completed: completed.contains(story.id),
                              onTap: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        StoryReaderScreen(story: story),
                                  ),
                                );
                                if (mounted) setState(() {});
                              },
                            );
                          }, childCount: stories.length),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisExtent: 210,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        sliver: SliverToBoxAdapter(
                          child: SafetyCard(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const QuizScreen(),
                              ),
                            ),
                            semanticLabel: 'Open quizzes',
                            child: const Row(
                              children: [
                                SafetyIconBadge(
                                  icon: Icons.quiz,
                                  label: 'Quiz',
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Quizzes',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(Icons.chevron_right),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.story,
    required this.completed,
    required this.onTap,
  });
  final Story story;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SafetyCard(
      onTap: onTap,
      semanticLabel:
          '${story.title}. ${completed ? 'Completed' : 'Not completed'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SafetyIconBadge(icon: _iconFor(story.icon), label: story.topic),
              const Spacer(),
              Semantics(
                label: completed ? 'Completed' : 'Not completed',
                child: Chip(
                  label: Text(completed ? 'Complete' : 'New'),
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(story.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(story.description, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  IconData _iconFor(String name) => switch (name) {
    'shield' => Icons.shield,
    'pan_tool' => Icons.pan_tool,
    'lock' => Icons.lock,
    'people' => Icons.people,
    'campaign' => Icons.campaign,
    _ => Icons.favorite,
  };
}

class _LibraryState extends StatelessWidget {
  const _LibraryState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SafetyIconBadge(icon: icon, label: title),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              SafetyButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
