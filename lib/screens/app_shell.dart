import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../repositories/flashcard_repository.dart';
import '../services/practice_session.dart';
import '../theme/app_theme.dart';
import 'placeholder_screen.dart';
import 'practice_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  late final PracticeSession _session;
  @override
  void initState() {
    super.initState();
    _session = PracticeSession(const MockFlashcardRepository());
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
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
                  const PlaceholderScreen(
                    icon: Icons.add_rounded,
                    title: 'Add phrase',
                    message: 'Phrase creation is coming in a future phase.',
                  ),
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
