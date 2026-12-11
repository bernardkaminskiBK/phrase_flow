import 'package:flutter/material.dart';

import '../models/flashcard.dart';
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
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 90),
              children: [
                Text(
                  'Statistics',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'A simple view of your practice — no deadlines or backlog.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 28),
                _Section(
                  title: 'Practice',
                  child: Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          value: '${data.completedSessions}',
                          label: 'Sessions',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Metric(
                          value: '${data.answerAttempts}',
                          label: 'Answers',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _Section(
                  title: 'Phrase library · ${data.libraryTotal}',
                  child: Column(
                    children: [
                      for (final group in PhraseGroup.values)
                        _GroupRow(
                          group: group,
                          count: data.count(group),
                          total: data.libraryTotal,
                        ),
                    ],
                  ),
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
    padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 8),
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

class _GroupRow extends StatelessWidget {
  const _GroupRow({
    required this.group,
    required this.count,
    required this.total,
  });
  final PhraseGroup group;
  final int count;
  final int total;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(group.label), Text('$count')],
        ),
        const SizedBox(height: 7),
        LinearProgressIndicator(
          value: total == 0 ? 0 : count / total,
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          backgroundColor: AppColors.surfaceRaised,
        ),
      ],
    ),
  );
}
