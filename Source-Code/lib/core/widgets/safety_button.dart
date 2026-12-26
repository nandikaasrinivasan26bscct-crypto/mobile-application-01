import 'package:material_ui/material_ui.dart';

enum SafetyButtonStyle { primary, secondary, text }

class SafetyButton extends StatelessWidget {
  const SafetyButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = SafetyButtonStyle.primary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final SafetyButtonStyle style;

  @override
  Widget build(BuildContext context) {
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: 8),
              Text(label),
            ],
          );

    final minimumSize = const Size.fromHeight(48);
    return Semantics(
      button: true,
      label: label,
      child: switch (style) {
        SafetyButtonStyle.primary => FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(minimumSize: minimumSize),
          child: child,
        ),
        SafetyButtonStyle.secondary => OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(minimumSize: minimumSize),
          child: child,
        ),
        SafetyButtonStyle.text => TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(minimumSize: minimumSize),
          child: child,
        ),
      },
    );
  }
}
