import 'package:flutter/material.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

class PhraseFlowApp extends StatelessWidget {
  const PhraseFlowApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PhraseFlow',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: const AppShell(),
  );
}
