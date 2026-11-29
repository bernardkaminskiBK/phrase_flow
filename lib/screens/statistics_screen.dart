import 'package:flutter/material.dart';

import '../models/statistics_snapshot.dart';
import '../repositories/statistics_repository.dart';
import '../theme/app_theme.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({
    super.key,
    required this.repository,
    required this.active,
  });
  final StatisticsRepository repository;
  final bool active;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Future<StatisticsSnapshot>? _snapshot;

  @override
  void initState() {
    super.initState();
    if (widget.active) _load();
  }

  @override
  void didUpdateWidget(covariant StatisticsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _load();
  }

  void _load() => setState(() {
    _snapshot = widget.repository.load(DateTime.now());
  });

  @override
  Widget build(BuildContext context) {
    if (!widget.active && _snapshot == null) return const SizedBox.shrink();
    return SafeArea(
      child: FutureBuilder<StatisticsSnapshot>(
        future: _snapshot,
        builder: (context, state) {
          if (!state.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = state.data!;
          return RefreshIndicator(
            onRefresh: () async => _load(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              children: [
                Text(
                  'Statistics',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'A clear view of your learning rhythm.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),
                _Section(
                  title: 'Today',
                  child: Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          value: '${data.todayCompleted} / ${data.todayTotal}',
                          label: 'Completed',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Metric(
                          value: '${data.accuracy}%',
                          label: 'Recall rate',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _Section(
                  title: 'Phrase library',
                  child: Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          value: '${data.libraryTotal}',
                          label: 'Total',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Metric(
                          value: '${data.newPhrases}',
                          label: 'New',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Metric(
                          value: '${data.duePhrases}',
                          label: 'Due',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _Section(
                  title: 'Last 7 days',
                  child: _ActivityChart(days: data.activity),
                ),
                const SizedBox(height: 18),
                _Section(
                  title: 'Needs attention',
                  child: _AttentionList(phrases: data.needsAttention),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 18),
        child,
      ],
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: AppColors.accent),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.days});
  final List<DailyActivity> days;
  @override
  Widget build(BuildContext context) {
    final maxValue = days.fold<int>(
      1,
      (max, day) => day.completed > max ? day.completed : max,
    );
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children:
            days.map((day) {
              final height = 14 + (day.completed / maxValue * 76);
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${day.completed}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      height: height,
                      width: 18,
                      decoration: BoxDecoration(
                        color:
                            day.completed == 0
                                ? AppColors.surfaceRaised
                                : AppColors.accent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      labels[day.date.weekday - 1],
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }
}

class _AttentionList extends StatelessWidget {
  const _AttentionList({required this.phrases});
  final List<AttentionPhrase> phrases;
  @override
  Widget build(BuildContext context) {
    if (phrases.isEmpty) {
      return Text(
        'Nothing needs extra attention yet.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    return Column(
      children:
          phrases.indexed.map((entry) {
            final phrase = entry.$2;
            return Padding(
              padding: EdgeInsets.only(
                bottom: entry.$1 == phrases.length - 1 ? 0 : 16,
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${phrase.incorrectCount}',
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          phrase.hungarian,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          phrase.english,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }
}
