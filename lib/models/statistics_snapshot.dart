class StatisticsSnapshot {
  const StatisticsSnapshot({
    required this.todayCompleted,
    required this.todayTotal,
    required this.todayCorrect,
    required this.todayIncorrect,
    required this.libraryTotal,
    required this.newPhrases,
    required this.duePhrases,
    required this.activity,
    required this.needsAttention,
  });

  final int todayCompleted;
  final int todayTotal;
  final int todayCorrect;
  final int todayIncorrect;
  final int libraryTotal;
  final int newPhrases;
  final int duePhrases;
  final List<DailyActivity> activity;
  final List<AttentionPhrase> needsAttention;

  int get todayAttempts => todayCorrect + todayIncorrect;
  int get accuracy =>
      todayAttempts == 0 ? 0 : (todayCorrect / todayAttempts * 100).round();
}

class DailyActivity {
  const DailyActivity({required this.date, required this.completed});
  final DateTime date;
  final int completed;
}

class AttentionPhrase {
  const AttentionPhrase({
    required this.hungarian,
    required this.english,
    required this.incorrectCount,
  });
  final String hungarian;
  final String english;
  final int incorrectCount;
}
