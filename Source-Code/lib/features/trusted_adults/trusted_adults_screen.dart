import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import '../parent/parent_access_screen.dart';
import 'trusted_adults_repository.dart';

class TrustedAdultsScreen extends StatefulWidget {
  const TrustedAdultsScreen({super.key});

  @override
  State<TrustedAdultsScreen> createState() => _TrustedAdultsScreenState();
}

class _TrustedAdultsScreenState extends State<TrustedAdultsScreen> {
  final _repository = TrustedAdultsRepository();
  late Future<TrustedAdultsData> _data;

  @override
  void initState() {
    super.initState();
    _data = _repository.load();
  }

  Future<void> _edit() async {
    final latest = await _data;
    if (!mounted) return;
    final allowed = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const ParentAccessScreen()));
    if (allowed != true || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            TrustedAdultEditor(initialData: latest, repository: _repository),
      ),
    );
    if (mounted) setState(() => _data = _repository.load());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<TrustedAdultsData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _TrustedAdultsError(
              onRetry: () => setState(() => _data = _repository.load()),
            );
          }
          final adults = snapshot.data!.adults;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SafetyHeader(
                title: 'Trusted Adults',
                subtitle: 'These are people or safe roles who can help.',
              ),
              const SizedBox(height: 16),
              SafetyCard(
                child: Text(
                  'If one trusted adult is unavailable or cannot help, move to a safer place and tell another trusted adult.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 16),
              if (adults.isEmpty)
                const SafetyCard(
                  child: Column(
                    children: [
                      SafetyIconBadge(
                        icon: Icons.people_outline,
                        label: 'No trusted adults',
                      ),
                      SizedBox(height: 12),
                      Text(
                        'A parent or carer can add a trusted adult to this list.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                for (final adult in adults) ...[
                  SafetyCard(
                    child: Row(
                      children: [
                        const SafetyIconBadge(
                          icon: Icons.person,
                          label: 'Trusted adult',
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                adult.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(adult.relationship),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              const SizedBox(height: 8),
              SafetyButton(
                label: 'Parent: manage trusted adults',
                style: SafetyButtonStyle.secondary,
                icon: Icons.lock_outline,
                onPressed: _edit,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TrustedAdultsError extends StatelessWidget {
  const _TrustedAdultsError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Trusted-adult details could not be opened. They were not discarded.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          SafetyButton(label: 'Try again', onPressed: onRetry),
        ],
      ),
    ),
  );
}

class TrustedAdultEditor extends StatefulWidget {
  const TrustedAdultEditor({
    required this.initialData,
    required this.repository,
    super.key,
  });
  final TrustedAdultsData initialData;
  final TrustedAdultsRepository repository;

  @override
  State<TrustedAdultEditor> createState() => _TrustedAdultEditorState();
}

class _TrustedAdultEditorState extends State<TrustedAdultEditor> {
  late List<TrustedAdult> _adults;
  late int _revision;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _adults = List.of(widget.initialData.adults);
    _revision = widget.initialData.revision;
  }

  Future<void> _editAdult([TrustedAdult? existing]) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final relationController = TextEditingController(
      text: existing?.relationship ?? '',
    );
    final contactController = TextEditingController(
      text: existing?.contact ?? '',
    );
    try {
      final adult = await showDialog<TrustedAdult>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(existing == null ? 'Add trusted adult' : 'Edit adult'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name or safe role',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: relationController,
                  decoration: const InputDecoration(labelText: 'Relationship'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contactController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Contact detail (optional)',
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Contact details stay private in parent settings and are not shown on the child list.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final relationship = relationController.text.trim();
                if (name.isEmpty || relationship.isEmpty) return;
                Navigator.of(dialogContext).pop(
                  TrustedAdult(
                    id:
                        existing?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    name: name,
                    relationship: relationship,
                    contact: contactController.text.trim().isEmpty
                        ? null
                        : contactController.text.trim(),
                  ),
                );
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      );
      if (adult == null || !mounted) return;
      setState(() {
        if (existing == null) {
          _adults.add(adult);
        } else {
          final index = _adults.indexWhere((item) => item.id == existing.id);
          if (index >= 0) _adults[index] = adult;
        }
      });
    } finally {
      nameController.dispose();
      relationController.dispose();
      contactController.dispose();
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.repository.save(
        adults: _adults,
        expectedRevision: _revision,
      );
      if (!mounted) return;
      _revision = saved.revision;
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save. The stored list was kept; reload before trying again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Trusted Adults')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final adult in _adults) ...[
            SafetyCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${adult.name}\n${adult.relationship}'
                      '${adult.contact == null ? '' : '\nPrivate contact saved'}',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit ${adult.name}',
                    onPressed: _saving ? null : () => _editAdult(adult),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Remove ${adult.name}',
                    onPressed: _saving
                        ? null
                        : () => setState(() => _adults.remove(adult)),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          SafetyButton(
            label: 'Add trusted adult',
            icon: Icons.add,
            onPressed: _saving ? null : _editAdult,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 12),
          SafetyButton(
            label: _saving ? 'Saving' : 'Save',
            style: SafetyButtonStyle.secondary,
            icon: Icons.save,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
