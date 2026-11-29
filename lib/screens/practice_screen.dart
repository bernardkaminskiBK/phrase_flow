import 'dart:async';

import 'package:flutter/material.dart';
import '../services/practice_session.dart';
import '../theme/app_theme.dart';
import '../widgets/practice_card.dart';
import '../widgets/practice_empty_state.dart';
import '../widgets/session_complete.dart';
import '../widgets/session_length_chooser.dart';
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
                        if (!session.needsSessionChoice) ...[
                          SessionProgress(session: session),
                          SizedBox(
                            height: constraints.maxHeight < 650 ? 20 : 32,
                          ),
                        ],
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
                              session.isLoading
                                  ? const _LoadingCard(key: ValueKey('loading'))
                                  : session.errorMessage != null
                                  ? _ErrorCard(
                                    key: const ValueKey('error'),
                                    message: session.errorMessage!,
                                    onRetry: session.initialize,
                                  )
                                  : session.needsSessionChoice
                                  ? SessionLengthChooser(
                                    key: const ValueKey('session-choice'),
                                    onSelected:
                                        (limit) => unawaited(
                                          session.createTodaySession(limit),
                                        ),
                                  )
                                  : session.isEmptySession
                                  ? const PracticeEmptyState(
                                    key: ValueKey('empty'),
                                  )
                                  : session.isComplete
                                  ? SessionComplete(
                                    key: const ValueKey('complete'),
                                    completedCards: session.completedCards,
                                    totalAttempts: session.totalAttempts,
                                    onReplay:
                                        () => unawaited(
                                          session.startBonusReplay(),
                                        ),
                                  )
                                  : PracticeCard(
                                    key: ValueKey(session.currentCard),
                                    card: session.currentCard!,
                                    isRevealed: session.isRevealed,
                                    onReveal: session.reveal,
                                    onAgain:
                                        () => unawaited(session.markAgain()),
                                    onGotIt:
                                        () => unawaited(session.markGotIt()),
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

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 280,
    child: Center(child: CircularProgressIndicator()),
  );
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({super.key, required this.message, required this.onRetry});
  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        const Icon(Icons.cloud_off_rounded, color: AppColors.textSecondary),
        const SizedBox(height: 14),
        Text(message, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
      ],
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
