import 'package:flutter/material.dart';

import 'repositories/daily_session_repository.dart';
import 'repositories/flashcard_repository.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

class PhraseFlowApp extends StatelessWidget {
  const PhraseFlowApp({super.key, this.flashcards, this.sessions});
  final FlashcardRepository? flashcards;
  final DailySessionRepository? sessions;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PhraseFlow',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark,
    home: AppShell(flashcards: flashcards, sessions: sessions),
  );
}
