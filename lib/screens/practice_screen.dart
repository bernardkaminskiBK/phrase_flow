import 'dart:async';

import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../services/practice_session.dart';
import '../theme/app_theme.dart';
import '../widgets/practice_card.dart';
import '../widgets/session_progress.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.session});
  final PracticeSession session;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final _answer = TextEditingController();
  bool _wrongAnswer = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _chooseMode(PracticeKind kind) async {
    final type = await showModalBottomSheet<PracticeType>(
      context: context,
      backgroundColor: AppColors.surface,
      builder:
          (context) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Choose practice mode',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed:
                        () => Navigator.pop(context, PracticeType.speaking),
                    icon: const Icon(Icons.record_voice_over_outlined),
                    label: const Text('Speaking'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed:
                        () => Navigator.pop(context, PracticeType.writing),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Writing'),
                  ),
                ],
              ),
            ),
          ),
    );
    if (type != null) widget.session.start(kind, type);
  }

  Future<void> _manageFocus() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder:
          (context) => AnimatedBuilder(
            animation: widget.session,
            builder:
                (context, _) => DraggableScrollableSheet(
                  expand: false,
                  initialChildSize: .75,
                  maxChildSize: .92,
                  builder:
                      (context, controller) => ListView(
                        controller: controller,
                        padding: const EdgeInsets.all(24),
                        children: [
                          Text(
                            'Choose learning phrases',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${widget.session.learning.length} / 5 selected',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 18),
                          ...widget.session.unassigned.map(
                            (card) => Card(
                              color: AppColors.surfaceRaised,
                              child: ListTile(
                                title: Text(card.english),
                                subtitle: Text(card.hungarian),
                                trailing: IconButton(
                                  tooltip: 'Add to Learning',
                                  onPressed:
                                      widget.session.learning.length >= 5
                                          ? null
                                          : () => unawaited(
                                            widget.session.moveToGroup(
                                              card.id!,
                                              PhraseGroup.learning,
                                            ),
                                          ),
                                  icon: const Icon(Icons.add_rounded),
                                ),
                              ),
                            ),
                          ),
                          if (widget.session.unassigned.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 30),
                              child: Text('No unassigned phrases available.'),
                            ),
                        ],
                      ),
                ),
          ),
    );
  }

  Future<void> _checkAnswer() async {
    final correct = await widget.session.checkWriting(_answer.text);
    if (!mounted) return;
    setState(() => _wrongAnswer = !correct);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: AnimatedBuilder(
      animation: widget.session,
      builder:
          (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 92),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Header(),
                    const SizedBox(height: 28),
                    if (widget.session.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (widget.session.errorMessage != null)
                      _ErrorState(
                        message: widget.session.errorMessage!,
                        onRetry: widget.session.refresh,
                      )
                    else if (widget.session.isComplete)
                      _SessionComplete(session: widget.session)
                    else if (widget.session.isPracticing)
                      _practice()
                    else
                      _Home(
                        session: widget.session,
                        onManageFocus: _manageFocus,
                        onStart: _chooseMode,
                      ),
                  ],
                ),
              ),
            ),
          ),
    ),
  );

  Widget _practice() {
    final session = widget.session;
    final card = session.currentCard!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SessionProgress(session: session),
        const SizedBox(height: 24),
        if (session.type == PracticeType.speaking)
          PracticeCard(
            key: ValueKey(card.id),
            card: card,
            isRevealed: session.isRevealed,
            onReveal: session.reveal,
            onAgain: () => unawaited(session.markAgain()),
            onGotIt: () {
              _answer.clear();
              unawaited(session.markGotIt());
            },
          )
        else
          _WritingCard(
            key: ValueKey(card.id),
            card: card,
            controller: _answer,
            revealed: session.isRevealed,
            wrongAnswer: _wrongAnswer,
            onCheck: () => unawaited(_checkAnswer()),
            onContinue: () {
              _answer.clear();
              setState(() => _wrongAnswer = false);
              unawaited(session.markGotIt());
            },
          ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            _answer.clear();
            setState(() => _wrongAnswer = false);
            session.endSession();
          },
          child: const Text('End session'),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.graphic_eq_rounded, color: AppColors.accent, size: 36),
      const SizedBox(width: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PhraseFlow', style: Theme.of(context).textTheme.titleLarge),
          Text(
            'Learn less. Use more.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ],
  );
}

class _Home extends StatelessWidget {
  const _Home({
    required this.session,
    required this.onManageFocus,
    required this.onStart,
  });
  final PracticeSession session;
  final VoidCallback onManageFocus;
  final ValueChanged<PracticeKind> onStart;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text("Let's practice", style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      _Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'YOUR CURRENT FOCUS',
              style: TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${session.learning.length} / 5',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(color: AppColors.accent),
            ),
            const SizedBox(height: 12),
            ...session.learning.map(
              (card) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(card.english),
                trailing: IconButton(
                  tooltip: 'Remove from Learning',
                  onPressed:
                      () => unawaited(
                        session.moveToGroup(card.id!, PhraseGroup.unassigned),
                      ),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ),
            ),
            if (session.learning.length < 5 &&
                session.unassigned.isNotEmpty) ...[
              OutlinedButton(
                onPressed: onManageFocus,
                child: const Text('Choose phrases'),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => unawaited(session.autoFill()),
                      child: const Text('Auto-fill'),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed:
                          () => unawaited(session.autoFill(random: true)),
                      child: const Text('Surprise me'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            FilledButton(
              onPressed:
                  session.learning.isEmpty
                      ? null
                      : () => onStart(PracticeKind.learning),
              child: const Text('Start practice'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      _Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${session.count(PhraseGroup.review)} phrases available',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Mixed review',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Up to 5 random phrases.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed:
                  session.count(PhraseGroup.review) == 0
                      ? null
                      : () => onStart(PracticeKind.review),
              child: const Text('Start review'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Mastered', style: Theme.of(context).textTheme.bodyMedium),
          Text(
            '${session.count(PhraseGroup.mastered)}',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppColors.accent),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'No deadlines. No backlog.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ],
  );
}

class _WritingCard extends StatelessWidget {
  const _WritingCard({
    super.key,
    required this.card,
    required this.controller,
    required this.revealed,
    required this.wrongAnswer,
    required this.onCheck,
    required this.onContinue,
  });
  final Flashcard card;
  final TextEditingController controller;
  final bool revealed;
  final bool wrongAnswer;
  final VoidCallback onCheck;
  final VoidCallback onContinue;
  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'TRANSLATE INTO ENGLISH',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.accent,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          card.hungarian,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 28),
        TextField(
          controller: controller,
          readOnly: revealed,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Type in English'),
        ),
        if (wrongAnswer && !revealed) ...[
          const SizedBox(height: 12),
          const Text(
            'Try again — correct phrase:',
            style: TextStyle(color: Colors.orangeAccent),
          ),
          const SizedBox(height: 6),
          Text(card.english, style: Theme.of(context).textTheme.titleMedium),
        ],
        if (revealed) ...[
          const SizedBox(height: 14),
          const Text(
            'Correct!',
            style: TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: revealed ? onContinue : onCheck,
          child: Text(revealed ? 'Continue' : 'Check answer'),
        ),
      ],
    ),
  );
}

class _SessionComplete extends StatefulWidget {
  const _SessionComplete({required this.session});
  final PracticeSession session;
  @override
  State<_SessionComplete> createState() => _SessionCompleteState();
}

class _SessionCompleteState extends State<_SessionComplete> {
  late final Map<int, PhraseGroup> _groups = {
    for (final card in widget.session.sessionCards) card.id!: card.group,
  };
  bool _limitError = false;

  Future<void> _save() async {
    final saved = await widget.session.saveResults(_groups);
    if (!saved && mounted) setState(() => _limitError = true);
  }

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Session complete!',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          '${widget.session.completedCards} / ${widget.session.totalCards} completed · ${widget.session.againCount} retries',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        const Text('Choose a category for each practiced phrase:'),
        const SizedBox(height: 12),
        ...widget.session.sessionCards.map(
          (card) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DropdownButtonFormField<PhraseGroup>(
              value: _groups[card.id],
              decoration: InputDecoration(labelText: card.english),
              items:
                  PhraseGroup.values
                      .map(
                        (group) => DropdownMenuItem(
                          value: group,
                          child: Text(group.label),
                        ),
                      )
                      .toList(),
              onChanged: (group) => setState(() => _groups[card.id!] = group!),
            ),
          ),
        ),
        if (_limitError) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.accent),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Learning can contain at most 5 phrases.',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        FilledButton(
          onPressed: () => unawaited(_save()),
          child: const Text('Save & finish'),
        ),
        TextButton(
          onPressed: widget.session.repeat,
          child: const Text('Practice again'),
        ),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      children: [
        Text(message),
        const SizedBox(height: 16),
        OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
