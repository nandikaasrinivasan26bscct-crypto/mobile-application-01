import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import 'parent_access_repository.dart';
import 'parent_guide_screen.dart';

class ParentAccessScreen extends StatefulWidget {
  const ParentAccessScreen({super.key});

  @override
  State<ParentAccessScreen> createState() => _ParentAccessScreenState();
}

class _ParentAccessScreenState extends State<ParentAccessScreen> {
  final _repository = ParentAccessRepository();
  final _controller = TextEditingController();
  final _confirmationController = TextEditingController();
  final _parentCheckController = TextEditingController();
  final _challengeA = Random.secure().nextInt(40) + 20;
  final _challengeB = Random.secure().nextInt(40) + 20;
  bool? _configured;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConfiguration();
  }

  Future<void> _loadConfiguration() async {
    try {
      final configured = await _repository.isConfigured();
      if (mounted) setState(() => _configured = configured);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Parent access settings could not be read on this device.',
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _confirmationController.dispose();
    _parentCheckController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final pin = _controller.text.trim();
    final confirmation = _confirmationController.text.trim();
    if (!RegExp(r'^\d{4,8}$').hasMatch(pin)) {
      setState(() => _error = 'Enter a code with 4 to 8 digits.');
      return;
    }
    if (_configured == false && pin != confirmation) {
      setState(() => _error = 'The two codes do not match.');
      return;
    }
    if (_configured == false &&
        int.tryParse(_parentCheckController.text.trim()) !=
            _challengeA + _challengeB) {
      setState(() => _error = 'Please complete the grown-up check first.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final allowed = await _repository.verifyOrCreate(
        pin,
        confirmation: _configured == false ? confirmation : null,
      );
      if (!mounted) return;
      if (!allowed) {
        setState(() {
          _busy = false;
          _error = 'The code is not correct. Try again.';
        });
        return;
      }
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error =
              'Parent access could not be checked or saved on this device.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parent Access')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SafetyHeader(
                  title: _configured == false
                      ? 'Set up parent access'
                      : 'For parents and carers',
                  subtitle: _configured == false
                      ? 'Choose a private 4 to 8 digit code. Keep it for parents or carers.'
                      : 'This gate protects editing and does not replace device security.',
                ),
                if (_configured == true) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'If the code is forgotten, clearing this app’s storage in Android Settings resets it and removes all local data.',
                  ),
                ],
                const SizedBox(height: 16),
                if (_configured == false) ...[
                  Text('Grown-up check: $_challengeA + $_challengeB = ?'),
                  TextField(
                    controller: _parentCheckController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Answer'),
                  ),
                  const SizedBox(height: 8),
                ],
                TextField(
                  controller: _controller,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  decoration: const InputDecoration(labelText: 'Access code'),
                  onSubmitted: (_) => _continue(),
                ),
                if (_configured == false) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _confirmationController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 8,
                    decoration: const InputDecoration(
                      labelText: 'Confirm access code',
                    ),
                    onSubmitted: (_) => _continue(),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SafetyButton(
                  label: _busy ? 'Please wait' : 'Continue',
                  icon: Icons.lock_open,
                  onPressed: _configured == null || _busy ? null : _continue,
                ),
                const SizedBox(height: 12),
                SafetyButton(
                  label: 'Open Parent Guide',
                  style: SafetyButtonStyle.secondary,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ParentGuideScreen(),
                    ),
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
