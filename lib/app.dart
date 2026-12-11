import 'package:flutter/material.dart';

import 'repositories/flashcard_repository.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

class PhraseFlowApp extends StatelessWidget {
  const PhraseFlowApp({super.key, this.flashcards});
  final FlashcardRepository? flashcards;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PhraseFlow',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: AppShell(flashcards: flashcards),
  );
}
