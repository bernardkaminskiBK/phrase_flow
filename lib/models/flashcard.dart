enum PhraseGroup {
  unassigned('Unassigned'),
  learning('Learning'),
  review('Review'),
  mastered('Mastered');

  const PhraseGroup(this.label);
  final String label;

  static PhraseGroup fromDatabase(Object? value) => values.firstWhere(
    (group) => group.name == value,
    orElse: () => PhraseGroup.unassigned,
  );
}

class Flashcard {
  const Flashcard({
    this.id,
    required this.hungarian,
    required this.english,
    this.pattern,
    required this.createdAt,
    this.lastReviewedAt,
    this.nextReviewAt,
    this.reviewLevel = 0,
    this.correctCount = 0,
    this.incorrectCount = 0,
    this.group = PhraseGroup.unassigned,
  });

  final int? id;
  final String hungarian;
  final String english;
  final String? pattern;
  final DateTime createdAt;
  final DateTime? lastReviewedAt;
  final DateTime? nextReviewAt;
  final int reviewLevel;
  final int correctCount;
  final int incorrectCount;
  final PhraseGroup group;

  bool get isNew => lastReviewedAt == null;

  Flashcard copyWith({
    int? id,
    String? hungarian,
    String? english,
    String? pattern,
    DateTime? lastReviewedAt,
    DateTime? nextReviewAt,
    int? reviewLevel,
    int? correctCount,
    int? incorrectCount,
    PhraseGroup? group,
  }) => Flashcard(
    id: id ?? this.id,
    hungarian: hungarian ?? this.hungarian,
    english: english ?? this.english,
    pattern: pattern ?? this.pattern,
    createdAt: createdAt,
    lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    nextReviewAt: nextReviewAt ?? this.nextReviewAt,
    reviewLevel: reviewLevel ?? this.reviewLevel,
    correctCount: correctCount ?? this.correctCount,
    incorrectCount: incorrectCount ?? this.incorrectCount,
    group: group ?? this.group,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'hungarian': hungarian,
    'english': english,
    'pattern': pattern,
    'created_at': createdAt.toIso8601String(),
    'last_reviewed_at': lastReviewedAt?.toIso8601String(),
    'next_review_at': nextReviewAt?.toIso8601String(),
    'review_level': reviewLevel,
    'correct_count': correctCount,
    'incorrect_count': incorrectCount,
    'phrase_group': group.name,
  };

  factory Flashcard.fromMap(Map<String, Object?> map) => Flashcard(
    id: map['id'] as int,
    hungarian: map['hungarian'] as String,
    english: map['english'] as String,
    pattern: map['pattern'] as String?,
    createdAt: DateTime.parse(map['created_at'] as String),
    lastReviewedAt: _dateFrom(map['last_reviewed_at']),
    nextReviewAt: _dateFrom(map['next_review_at']),
    reviewLevel: map['review_level'] as int,
    correctCount: map['correct_count'] as int,
    incorrectCount: map['incorrect_count'] as int,
    group: PhraseGroup.fromDatabase(map['phrase_group']),
  );

  static DateTime? _dateFrom(Object? value) =>
      value == null ? null : DateTime.parse(value as String);
}
