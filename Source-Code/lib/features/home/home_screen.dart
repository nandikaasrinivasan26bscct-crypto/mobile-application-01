import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import '../learning/quiz_screen.dart';
import '../learning/story_library_screen.dart';
import '../learning/story_reader_screen.dart';
import '../trusted_adults/trusted_adults_screen.dart';
import '../parent/parent_guide_screen.dart';
import '../progress/progress_repository.dart';
import '../learning/content_repository.dart';
import '../learning/models.dart';

typedef _DashboardData = ({
  ProgressSnapshot progress,
  List<Story> stories,
  List<SafetyQuiz> quizzes,
});

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _progress = ProgressRepository();
  final _content = ContentRepository();
  late Future<_DashboardData> _dashboard;
  int _revision = -1;

  @override
  void initState() {
    super.initState();
    _dashboard = _loadDashboard();
  }

  Future<_DashboardData> _loadDashboard() async {
    final progress = await _progress.load();
    final stories = await _content.loadStories();
    final quizzes = await _content.loadQuizzes();
    return (progress: progress, stories: stories, quizzes: quizzes);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: ProgressRepository.revision,
        builder: (context, revision, _) {
          if (_revision != revision) {
            _revision = revision;
            _dashboard = _loadDashboard();
          }
          return FutureBuilder<_DashboardData>(
            future: _dashboard,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Learning progress could not be loaded.'),
                        const SizedBox(height: 12),
                        SafetyButton(
                          label: 'Try again',
                          onPressed: () {
                            setState(() {
                              _revision = -1;
                              _dashboard = _loadDashboard();
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }
              final data = snapshot.data!;
              final completedStories = data.progress.completedStoryIds;
              final completedQuizzes = data.progress.completedQuizIds;
              final total = data.stories.length + data.quizzes.length;
              final completedCount =
                  completedStories.length + completedQuizzes.length;
              final progress = total == 0 ? 0.0 : completedCount / total;
              final nextStory = data.stories.where(
                (story) => !completedStories.contains(story.id),
              );
              final nextQuiz = data.quizzes.where(
                (quiz) => !completedQuizzes.contains(quiz.id),
              );
              final nextLabel = nextStory.isNotEmpty
                  ? 'Continue with ${nextStory.first.title}'
                  : nextQuiz.isNotEmpty
                  ? 'Try ${nextQuiz.first.title}'
                  : 'You explored every activity. Choose one to revisit.';
              final nextRoute = nextStory.isNotEmpty
                  ? StoryReaderScreen(story: nextStory.first)
                  : nextQuiz.isNotEmpty
                  ? QuizRunScreen(quiz: nextQuiz.first)
                  : null;

              return LayoutBuilder(
                builder: (context, constraints) {
                  final padding = constraints.maxWidth < 600 ? 16.0 : 24.0;
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(padding),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SafetyHeader(
                              title: 'Welcome',
                              subtitle: 'Let’s learn about staying safe.',
                            ),
                            const SizedBox(height: 24),
                            SafetyProgressIndicator(
                              value: progress,
                              label: 'Learning activities completed',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${completedStories.length} stories, '
                              '${completedQuizzes.length} quizzes and '
                              '${data.progress.completedTopicIds.length} topics explored. Every step helps you learn.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            SafetyCard(
                              onTap: nextRoute == null
                                  ? null
                                  : () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => nextRoute,
                                      ),
                                    ),
                              semanticLabel: nextLabel,
                              child: Row(
                                children: [
                                  const SafetyIconBadge(
                                    icon: Icons.lightbulb_outline,
                                    label: 'Suggested activity',
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      nextLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  if (nextRoute != null)
                                    const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            _ActionGrid(
                              children: [
                                _HomeAction(
                                  icon: Icons.menu_book,
                                  title: 'Stories',
                                  subtitle: 'Read a safety story',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const StoryLibraryScreen(),
                                    ),
                                  ),
                                ),
                                _HomeAction(
                                  icon: Icons.quiz,
                                  title: 'Quiz',
                                  subtitle: 'Practice what you learned',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const QuizScreen(),
                                    ),
                                  ),
                                ),
                                _HomeAction(
                                  icon: Icons.people,
                                  title: 'Trusted Adults',
                                  subtitle: 'See who can help',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const TrustedAdultsScreen(),
                                    ),
                                  ),
                                ),
                                _HomeAction(
                                  icon: Icons.family_restroom,
                                  title: 'Parent Guide',
                                  subtitle: 'For parents and carers',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const ParentGuideScreen(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 540;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: children
              .map(
                (child) => SizedBox(
                  width: twoColumns
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth,
                  child: child,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SafetyCard(
      onTap: onTap,
      semanticLabel: '$title: $subtitle',
      child: Row(
        children: [
          SafetyIconBadge(icon: icon, label: title),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(subtitle),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
