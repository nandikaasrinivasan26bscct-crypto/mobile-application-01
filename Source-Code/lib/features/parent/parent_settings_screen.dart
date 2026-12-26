import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import '../progress/progress_repository.dart';
import '../trusted_adults/trusted_adults_repository.dart';

class ParentSettingsScreen extends StatefulWidget {
  const ParentSettingsScreen({super.key});

  @override
  State<ParentSettingsScreen> createState() => _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends State<ParentSettingsScreen> {
  final _progress = ProgressRepository();
  final _adults = TrustedAdultsRepository();
  bool _busy = false;
  String? _message;
  String? _error;

  Future<bool> _confirm(String title, String details) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(details),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _clearProgress() async {
    if (!await _confirm(
      'Clear learning progress?',
      'Completed story, quiz and topic markers will be removed. Stories and quizzes remain available.',
    )) {
      return;
    }
    await _run(() async {
      await _progress.clear();
      return 'Learning progress was cleared.';
    });
  }

  Future<void> _clearAdults() async {
    if (!await _confirm(
      'Remove trusted adults?',
      'Names, relationships and optional contact details on this device will be deleted.',
    )) {
      return;
    }
    await _run(() async {
      final data = await _adults.load();
      await _adults.save(adults: const [], expectedRevision: data.revision);
      return 'Trusted-adult details were removed.';
    });
  }

  Future<void> _run(Future<String> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
      _error = null;
    });
    try {
      final message = await action();
      if (mounted) setState(() => _message = message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'The data could not be changed. Existing data has been kept.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Parent Settings')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SafetyHeader(
            title: 'On-device data',
            subtitle: 'Learning content is bundled. Progress and parent-managed records stay on this device.',
          ),
          const SizedBox(height: 16),
          SafetyButton(
            label: _busy ? 'Please wait' : 'Clear learning progress',
            style: SafetyButtonStyle.secondary,
            icon: Icons.restart_alt,
            onPressed: _busy ? null : _clearProgress,
          ),
          const SizedBox(height: 12),
          SafetyButton(
            label: 'Delete trusted-adult details',
            style: SafetyButtonStyle.secondary,
            icon: Icons.delete_outline,
            onPressed: _busy ? null : _clearAdults,
          ),
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(_message!, textAlign: TextAlign.center),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    ),
  );
}
