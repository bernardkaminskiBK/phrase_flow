import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/app_database.dart';
import '../repositories/daily_session_repository.dart';
import '../repositories/flashcard_repository.dart';
import '../services/practice_session.dart';
import '../theme/app_theme.dart';
import 'add_phrase_screen.dart';
import 'placeholder_screen.dart';
import 'practice_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.flashcards, this.sessions});
  final FlashcardRepository? flashcards;
  final DailySessionRepository? sessions;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  late final PracticeSession _session;
  late final FlashcardRepository _flashcards;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _flashcards =
        widget.flashcards ?? SqfliteFlashcardRepository(AppDatabase.instance);
    _session = PracticeSession(
      flashcards: _flashcards,
      sessions:
          widget.sessions ??
          SqfliteDailySessionRepository(AppDatabase.instance),
    );
    unawaited(_session.initialize());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_session.refreshForToday());
    }
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: AppColors.surface,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    child: Scaffold(
      body: Column(
        children: [
          Container(
            height: MediaQuery.paddingOf(context).top + 2,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                bottom: BorderSide(color: AppColors.accent, width: 2),
              ),
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  PracticeScreen(session: _session),
                  AddPhraseScreen(repository: _flashcards),
                  const PlaceholderScreen(
                    icon: Icons.bar_chart_rounded,
                    title: 'Statistics',
                    message: 'Your learning insights will appear here.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected:
            (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Add phrase',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Statistics',
          ),
        ],
      ),
    ),
  );
}
