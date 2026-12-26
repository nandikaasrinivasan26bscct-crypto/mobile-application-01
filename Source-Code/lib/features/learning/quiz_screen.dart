import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import '../progress/progress_repository.dart';
import 'content_repository.dart';
import 'models.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _repository = ContentRepository();
  late final Future<List<SafetyQuiz>> _quizzes = _repository.loadQuizzes();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Safety Quizzes')),
      body: FutureBuilder<List<SafetyQuiz>>(
        future: _quizzes,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? const Center(child: Text('The quizzes could not be loaded.'))
                : const Center(child: CircularProgressIndicator());
          }
          final quizzes = snapshot.data!;
          if (quizzes.isEmpty) {
            return const Center(
              child: Text('Quizzes will be available in a future update.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: quizzes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return SafetyCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => QuizRunScreen(quiz: quiz)),
                ),
                semanticLabel: '${quiz.title}. ${quiz.description}',
                child: Row(
                  children: [
                    const SafetyIconBadge(icon: Icons.quiz, label: 'Quiz'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quiz.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(quiz.description),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class QuizRunScreen extends StatefulWidget {
  const QuizRunScreen({required this.quiz, super.key});
  final SafetyQuiz quiz;

  @override
  State<QuizRunScreen> createState() => _QuizRunScreenState();
}

class _QuizRunScreenState extends State<QuizRunScreen> {
  int _questionIndex = 0;
  int? _selected;
  bool _submitted = false;
  String? _completionError;

  void _reset() {
    setState(() {
      _questionIndex = 0;
      _selected = null;
      _submitted = false;
      _completionError = null;
    });
  }

  Future<void> _finishQuiz() async {
    try {
      await ProgressRepository().completeQuiz(
        widget.quiz.id,
        topicIds: widget.quiz.topicIds,
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _completionError = 'Quiz completion could not be saved. Check device storage and try again.',
        );
      }
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quiz complete'),
        content: const Text(
          'You practised an important safety lesson. Every try is a chance to learn.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _reset();
            },
            child: const Text('Try again'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.quiz.questions[_questionIndex];
    final last = _questionIndex == widget.quiz.questions.length - 1;

    return Scaffold(
      appBar: AppBar(title: Text(widget.quiz.title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SafetyProgressIndicator(
                          value:
                              (_questionIndex + 1) /
                              widget.quiz.questions.length,
                          label:
                              'Question ${_questionIndex + 1} of ${widget.quiz.questions.length}',
                        ),
                        const SizedBox(height: 24),
                        Text(
                          question.prompt,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 16),
                        for (var i = 0; i < question.choices.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SafetyCard(
                              onTap: _submitted
                                  ? null
                                  : () => setState(() => _selected = i),
                              semanticLabel: question.choices[i],
                              child: Row(
                                children: [
                                  Radio<int>(
                                    value: i,
                                    // ignore: deprecated_member_use
                                    groupValue: _selected,
                                    // ignore: deprecated_member_use
                                    onChanged: _submitted
                                        ? null
                                        : (value) =>
                                              setState(() => _selected = value),
                                  ),
                                  Expanded(child: Text(question.choices[i])),
                                ],
                              ),
                            ),
                          ),
                        if (_submitted) ...[
                          const SizedBox(height: 8),
                          SafetyCard(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SafetyIconBadge(
                                  icon: _selected == question.answer
                                      ? Icons.check_circle
                                      : Icons.lightbulb_outline,
                                  label: _selected == question.answer
                                      ? 'Helpful choice'
                                      : 'Learning feedback',
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(question.explanation)),
                              ],
                            ),
                          ),
                        ],
                        if (_completionError != null) ...[
                          const SizedBox(height: 12),
                          SafetyCard(
                            child: Text(
                              _completionError!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SafetyButton(
                    label: !_submitted
                        ? 'Check answer'
                        : last
                        ? 'Finish'
                        : 'Next',
                    onPressed: _submitted
                        ? () {
                            if (last) {
                              _finishQuiz();
                            } else {
                              setState(() {
                                _questionIndex++;
                                _selected = null;
                                _submitted = false;
                              });
                            }
                          }
                        : _selected == null
                        ? null
                        : () => setState(() => _submitted = true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
