import 'dart:convert';

class DailySession {
  const DailySession({
    required this.date,
    required this.selectedIds,
    required this.queueIds,
    required this.completedIds,
    this.correctAttempts = 0,
    this.incorrectAttempts = 0,
    this.isComplete = false,
  });

  final String date;
  final List<int> selectedIds;
  final List<int> queueIds;
  final List<int> completedIds;
  final int correctAttempts;
  final int incorrectAttempts;
  final bool isComplete;

  int get totalAttempts => correctAttempts + incorrectAttempts;

  DailySession copyWith({
    List<int>? queueIds,
    List<int>? completedIds,
    int? correctAttempts,
    int? incorrectAttempts,
    bool? isComplete,
  }) => DailySession(
    date: date,
    selectedIds: selectedIds,
    queueIds: queueIds ?? this.queueIds,
    completedIds: completedIds ?? this.completedIds,
    correctAttempts: correctAttempts ?? this.correctAttempts,
    incorrectAttempts: incorrectAttempts ?? this.incorrectAttempts,
    isComplete: isComplete ?? this.isComplete,
  );

  Map<String, Object?> toMap() => {
    'session_date': date,
    'selected_ids': jsonEncode(selectedIds),
    'queue_ids': jsonEncode(queueIds),
    'completed_ids': jsonEncode(completedIds),
    'correct_attempts': correctAttempts,
    'incorrect_attempts': incorrectAttempts,
    'is_complete': isComplete ? 1 : 0,
  };

  factory DailySession.fromMap(Map<String, Object?> map) => DailySession(
    date: map['session_date'] as String,
    selectedIds: _idsFrom(map['selected_ids'] as String),
    queueIds: _idsFrom(map['queue_ids'] as String),
    completedIds: _idsFrom(map['completed_ids'] as String),
    correctAttempts: map['correct_attempts'] as int,
    incorrectAttempts: map['incorrect_attempts'] as int,
    isComplete: map['is_complete'] == 1,
  );

  static List<int> _idsFrom(String value) =>
      (jsonDecode(value) as List<dynamic>).cast<int>();
}
