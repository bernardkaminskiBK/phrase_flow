import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SessionComplete extends StatelessWidget {
  const SessionComplete({
    super.key,
    required this.completedCards,
    required this.totalAttempts,
    required this.onRestart,
  });
  final int completedCards;
  final int totalAttempts;
  final VoidCallback onRestart;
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
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.success.withValues(alpha: 0.35),
            ),
          ),
          child: const Icon(
            Icons.check_rounded,
            color: AppColors.success,
            size: 32,
          ),
        ),
        const SizedBox(height: 22),
        Text('Session complete', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          'Nice work. Every phrase is one step closer to becoming automatic.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            Expanded(
              child: _Stat(value: '$completedCards', label: 'Completed'),
            ),
            const SizedBox(width: 12),
            Expanded(child: _Stat(value: '$totalAttempts', label: 'Attempts')),
          ],
        ),
        const SizedBox(height: 26),
        FilledButton.icon(
          onPressed: onRestart,
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Practice again'),
        ),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 17),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: AppColors.accent),
        ),
        const SizedBox(height: 3),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}
