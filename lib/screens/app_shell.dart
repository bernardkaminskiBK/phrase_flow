import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/app_database.dart';
import '../repositories/flashcard_repository.dart';
import '../repositories/statistics_repository.dart';
import '../services/practice_session.dart';
import '../theme/app_theme.dart';
import 'add_phrase_screen.dart';
import 'practice_screen.dart';
import 'statistics_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.flashcards});
  final FlashcardRepository? flashcards;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  late final PracticeSession _session;
  late final FlashcardRepository _flashcards;
  late final StatisticsRepository _statistics;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _flashcards =
        widget.flashcards ?? SqfliteFlashcardRepository(AppDatabase.instance);
    _statistics = SqfliteStatisticsRepository(AppDatabase.instance);
    _session = PracticeSession(flashcards: _flashcards);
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
      unawaited(_session.refresh());
    }
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: AppColors.surface,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      // systemNavigationBarColor: Colors.transparent,
      // systemNavigationBarDividerColor: Colors.transparent,
      // systemNavigationBarIconBrightness: Brightness.light,
      // systemNavigationBarContrastEnforced: false,
    ),
    child: Scaffold(
      extendBody: true,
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
                  AddPhraseScreen(
                    repository: _flashcards,
                    onPhraseDeleted: _session.removeDeletedCard,
                    onPhraseUpdated: _session.updateEditedCard,
                  ),
                  StatisticsScreen(
                    repository: _statistics,
                    active: _selectedIndex == 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.accent, width: 2),
          ),
          child: NavigationBar(
            height: 56,
            labelPadding: EdgeInsets.zero,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
              if (index == 0) unawaited(_session.refresh());
            },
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
      ),
    ),
  );
}
