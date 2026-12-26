import 'package:material_ui/material_ui.dart';

import 'app/theme.dart';
import 'app/app_shell.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Women & Child Safety',
      debugShowCheckedModeBanner: false,
      theme: SafetyTheme.light,
      darkTheme: SafetyTheme.dark,
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
