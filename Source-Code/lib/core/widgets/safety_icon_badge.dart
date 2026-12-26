import 'package:material_ui/material_ui.dart';

class SafetyIconBadge extends StatelessWidget {
  const SafetyIconBadge({
    required this.icon,
    this.label,
    this.backgroundColor,
    this.foregroundColor,
    super.key,
  });

  final IconData icon;
  final String? label;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: label,
      child: ExcludeSemantics(
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: backgroundColor ?? colorScheme.primaryContainer,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
          ),
          child: Icon(
            icon,
            size: 26,
            color: foregroundColor ?? colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
