import 'package:flutter/material.dart';
import '../models/flashcard.dart';
import '../theme/app_theme.dart';

class PracticeCard extends StatelessWidget {
  const PracticeCard({
    super.key,
    required this.card,
    required this.isRevealed,
    required this.onReveal,
    required this.onAgain,
    required this.onGotIt,
  });
  final Flashcard card;
  final bool isRevealed;
  final VoidCallback onReveal;
  final VoidCallback onAgain;
  final VoidCallback onGotIt;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'TRANSLATE INTO ENGLISH',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.accent,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 36),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 90),
          child: Center(
            child: Text(
              card.hungarian,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Say it out loud.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 32),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: isRevealed ? _Answer(card: card) : const SizedBox.shrink(),
        ),
        if (isRevealed) const SizedBox(height: 24),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child:
              isRevealed
                  ? _FeedbackButtons(
                    key: const ValueKey('feedback'),
                    onAgain: onAgain,
                    onGotIt: onGotIt,
                  )
                  : FilledButton(
                    key: const ValueKey('reveal'),
                    onPressed: onReveal,
                    child: const Text('Reveal answer'),
                  ),
        ),
      ],
    ),
  );
}

class _Answer extends StatelessWidget {
  const _Answer({required this.card});
  final Flashcard card;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Text(
      card.english,
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}

class _FeedbackButtons extends StatelessWidget {
  const _FeedbackButtons({
    super.key,
    required this.onAgain,
    required this.onGotIt,
  });
  final VoidCallback onAgain;
  final VoidCallback onGotIt;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _FeedbackButton(
          label: 'Again',
          caption: "Couldn't remember",
          icon: Icons.refresh_rounded,
          color: AppColors.danger,
          onPressed: onAgain,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _FeedbackButton(
          label: 'Got it',
          caption: 'Remembered it',
          icon: Icons.check_rounded,
          color: AppColors.success,
          onPressed: onGotIt,
        ),
      ),
    ],
  );
}

class _FeedbackButton extends StatelessWidget {
  const _FeedbackButton({
    required this.label,
    required this.caption,
    required this.icon,
    required this.color,
    required this.onPressed,
  });
  final String label;
  final String caption;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      side: BorderSide(color: color.withValues(alpha: 0.45)),
      backgroundColor: color.withValues(alpha: 0.07),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    child: Column(
      children: [
        Icon(icon, size: 21),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(
          caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color.withValues(alpha: 0.72), fontSize: 10),
        ),
      ],
    ),
  );
}
