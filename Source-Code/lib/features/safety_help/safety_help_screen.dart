import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';

class SafetyHelpScreen extends StatelessWidget {
  const SafetyHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SafetyHeader(
            title: 'Safety Help',
            subtitle: 'You can take steps to get help.',
          ),
          const SizedBox(height: 16),
          _HelpCard(
            icon: Icons.directions_run,
            title: 'Move to safety',
            text:
                'If you feel unsafe, go to a place or person that feels safer.',
          ),
          const SizedBox(height: 12),
          _HelpCard(
            icon: Icons.people,
            title: 'Tell a trusted adult',
            text: 'Tell what happened in your own words. You do not need perfect details.',
          ),
          const SizedBox(height: 12),
          _HelpCard(
            icon: Icons.record_voice_over,
            title: 'Keep telling',
            text: 'If the first adult cannot help, tell another trusted adult until someone listens.',
          ),
          const SizedBox(height: 12),
          _HelpCard(
            icon: Icons.phone_in_talk,
            title: 'Contact local help',
            text: 'Ask a trusted adult to contact the appropriate local emergency or safeguarding service.',
          ),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({
    required this.icon,
    required this.title,
    required this.text,
  });
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SafetyCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafetyIconBadge(icon: icon, label: title),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(text),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
