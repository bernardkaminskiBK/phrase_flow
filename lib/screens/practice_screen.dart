import 'package:flutter/material.dart';
import '../services/practice_session.dart';
import '../theme/app_theme.dart';
import '../widgets/practice_card.dart';
import '../widgets/session_complete.dart';
import '../widgets/session_progress.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, required this.session});
  final PracticeSession session;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: AnimatedBuilder(
      animation: session,
      builder:
          (context, _) => LayoutBuilder(
            builder: (context, constraints) {
              final padding = constraints.maxWidth < 380 ? 18.0 : 24.0;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(padding, 24, padding, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Header(),
                        const SizedBox(height: 32),
                        SessionProgress(session: session),
                        SizedBox(height: constraints.maxHeight < 650 ? 20 : 32),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          child:
                              session.isComplete
                                  ? SessionComplete(
                                    key: const ValueKey('complete'),
                                    completedCards: session.completedCards,
                                    totalAttempts: session.totalAttempts,
                                    onRestart: session.restart,
                                  )
                                  : PracticeCard(
                                    key: ValueKey(session.currentCard),
                                    card: session.currentCard!,
                                    isRevealed: session.isRevealed,
                                    onReveal: session.reveal,
                                    onAgain: session.markAgain,
                                    onGotIt: session.markGotIt,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(Icons.graphic_eq_rounded, color: AppColors.accent),
      ),
      const SizedBox(width: 14),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PhraseFlow', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            'Learn less. Use more.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ],
  );
}
