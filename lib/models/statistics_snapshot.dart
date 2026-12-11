import 'flashcard.dart';

class StatisticsSnapshot {
  const StatisticsSnapshot({
    required this.completedSessions,
    required this.answerAttempts,
    required this.groupCounts,
  });

  final int completedSessions;
  final int answerAttempts;
  final Map<PhraseGroup, int> groupCounts;

  int get libraryTotal =>
      groupCounts.values.fold(0, (sum, count) => sum + count);
  int count(PhraseGroup group) => groupCounts[group] ?? 0;
}
