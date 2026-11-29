import 'package:flutter/material.dart';

import '../services/practice_config.dart';
import '../theme/app_theme.dart';

class SessionLengthChooser extends StatelessWidget {
  const SessionLengthChooser({super.key, required this.onSelected});
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.tune_rounded, color: AppColors.accent, size: 32),
        const SizedBox(height: 18),
        Text(
          'Choose today’s practice',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Pick a pace that fits your day. This choice is locked once the session starts.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 26),
        _ChoiceButton(
          title: 'Quick practice',
          subtitle: '5 phrases · up to 2 new',
          icon: Icons.bolt_rounded,
          onPressed: () => onSelected(quickPracticeLimit),
        ),
        const SizedBox(height: 12),
        _ChoiceButton(
          title: 'Full practice',
          subtitle: '10 phrases · up to 3 new',
          icon: Icons.auto_awesome_rounded,
          primary: true,
          onPressed: () => onSelected(dailyPracticeLimit),
        ),
      ],
    ),
  );
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: primary ? AppColors.onAccent : AppColors.textPrimary,
      backgroundColor: primary ? AppColors.accent : AppColors.surfaceRaised,
      side: BorderSide(color: primary ? AppColors.accent : AppColors.border),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    child: Row(
      children: [
        Icon(icon),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color:
                      primary
                          ? AppColors.onAccent.withValues(alpha: 0.75)
                          : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.arrow_forward_rounded, size: 20),
      ],
    ),
  );
}
