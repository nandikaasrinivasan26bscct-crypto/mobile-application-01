import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import '../progress/progress_repository.dart';
import 'models.dart';

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({required this.story, super.key});
  final Story story;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  int _pageIndex = 0;
  bool _saving = false;
  String? _saveError;

  Future<void> _finish() async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ProgressRepository().completeStory(
        widget.story.id,
        topicId: widget.story.topicId,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = 'Progress could not be saved. Check device storage and try again.';
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Story complete'),
        content: Text(
          '${widget.story.takeaway}\n\nYou did something kind by learning today.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Back to stories'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.story.pages[_pageIndex];
    final progress = (_pageIndex + 1) / widget.story.pages.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.story.title),
        leading: IconButton(
          tooltip: 'Back to library',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 600;
            final fallbackIllustration = Container(
              height: compact ? 180 : 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: const BorderRadius.all(Radius.circular(24)),
              ),
              child: SafetyIconBadge(
                icon: Icons.auto_stories,
                label: 'Illustration guidance: ${page.guidance}',
              ).center(),
            );
            final illustration = page.image == null
                ? fallbackIllustration
                : ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(24)),
                    child: Image.asset(
                      page.image!,
                      height: compact ? 180 : 260,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      semanticLabel: page.guidance,
                      errorBuilder: (_, _, _) => fallbackIllustration,
                    ),
                  );

            return Center(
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
                              value: progress,
                              label:
                                  'Page ${_pageIndex + 1} of ${widget.story.pages.length}',
                            ),
                            const SizedBox(height: 16),
                            illustration,
                            const SizedBox(height: 20),
                            Text(
                              page.text,
                              style: Theme.of(context).textTheme.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Semantics(
                              label: 'Illustration guidance',
                              child: Text(
                                page.guidance,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            if (_saveError != null) ...[
                              const SizedBox(height: 16),
                              SafetyCard(
                                child: Text(
                                  _saveError!,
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
                      child: Row(
                        children: [
                          Expanded(
                            child: SafetyButton(
                              label: 'Previous',
                              style: SafetyButtonStyle.secondary,
                              icon: Icons.chevron_left,
                              onPressed: _pageIndex == 0
                                  ? null
                                  : () => setState(() => _pageIndex--),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SafetyButton(
                              label: _pageIndex == widget.story.pages.length - 1
                                  ? 'Finish'
                                  : 'Next',
                              icon: _pageIndex == widget.story.pages.length - 1
                                  ? Icons.check
                                  : Icons.chevron_right,
                              onPressed: _saving
                                  ? null
                                  : () {
                                      if (_pageIndex ==
                                          widget.story.pages.length - 1) {
                                        _finish();
                                      } else {
                                        setState(() => _pageIndex++);
                                      }
                                    },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

extension on Widget {
  Widget center() => Center(child: this);
}
