import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safety_learning/app/theme.dart';
import 'package:safety_learning/core/widgets/widgets.dart';

void main() {
  testWidgets('SafetyButton exposes a 48-pixel control', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SafetyTheme.light,
        home: Scaffold(
          body: SafetyButton(label: 'Continue', onPressed: () {}),
        ),
      ),
    );

    expect(find.text('Continue'), findsOneWidget);
    final button = tester.getSize(find.byType(FilledButton));
    expect(button.height, greaterThanOrEqualTo(48));
  });

  testWidgets('SafetyProgressIndicator reports clamped progress', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SafetyTheme.light,
        home: const Scaffold(
          body: SafetyProgressIndicator(value: 1.4, label: 'Story progress'),
        ),
      ),
    );

    expect(find.text('100%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('SafetyHeader and card render together', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SafetyTheme.light,
        home: const Scaffold(
          body: SafetyCard(
            semanticLabel: 'Learning activity',
            child: SafetyHeader(
              title: 'Safe choices',
              subtitle: 'Take your time',
              leading: SafetyIconBadge(icon: Icons.favorite, label: 'Safety'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Safe choices'), findsOneWidget);
    expect(find.text('Take your time'), findsOneWidget);
    expect(find.byType(SafetyIconBadge), findsOneWidget);
  });
}
