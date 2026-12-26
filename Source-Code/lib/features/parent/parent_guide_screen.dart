import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import 'parent_access_screen.dart';
import 'parent_settings_screen.dart';

class ParentGuideScreen extends StatelessWidget {
  const ParentGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const guidance = [
      (
        'Listen calmly',
        'Give the child time and avoid looking shocked, angry or doubtful.',
      ),
      (
        'Believe and reassure',
        'Say that telling was the right thing and that the child is not to blame.',
      ),
      (
        'Avoid repeated questioning',
        'Use the child’s words and seek appropriately trained support.',
      ),
      (
        'Take action safely',
        'Move to safety, limit further risk and follow local safeguarding procedures.',
      ),
      (
        'Use local help',
        'The app cannot contact emergency or safeguarding services automatically.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Parent Guide')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final item in guidance) ...[
              SafetyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.$1,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(item.$2),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            SafetyButton(
              label: 'Protected parent settings',
              style: SafetyButtonStyle.secondary,
              icon: Icons.lock_outline,
              onPressed: () async {
                final allowed = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => const ParentAccessScreen()),
                );
                if (allowed != true || !context.mounted) return;
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ParentSettingsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
