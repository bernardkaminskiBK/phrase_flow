import 'package:flutter/material.dart';
import '../services/practice_session.dart';
import '../theme/app_theme.dart';

class SessionProgress extends StatelessWidget {
  const SessionProgress({super.key, required this.session});
  final PracticeSession session;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Daily practice progress',
    value: '${session.completedCards} of ${session.totalCards}',
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Daily practice',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${session.completedCards} / ${session.totalCards}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.accent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: session.progress),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder:
                (context, value, _) => LinearProgressIndicator(
                  minHeight: 5,
                  value: value,
                  backgroundColor: AppColors.surfaceRaised,
                  valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                ),
          ),
        ),
      ],
    ),
  );
}
