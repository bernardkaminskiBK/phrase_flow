import '../models/flashcard.dart';
import 'practice_config.dart';

class DailySessionGenerator {
  const DailySessionGenerator();

  List<Flashcard> generate({
    required List<Flashcard> library,
    required DateTime now,
    bool isInitialSession = false,
    int practiceLimit = dailyPracticeLimit,
    int newPhraseLimit = dailyNewPhraseLimit,
  }) {
    if (isInitialSession) {
      final initial = [...library]..sort(_byCreation);
      return initial.take(practiceLimit).toList();
    }

    final startOfTomorrow = DateTime(now.year, now.month, now.day + 1);
    final due =
        library.where((card) {
            return !card.isNew &&
                card.nextReviewAt != null &&
                card.nextReviewAt!.isBefore(startOfTomorrow);
          }).toList()
          ..sort((left, right) {
            final byDue = left.nextReviewAt!.compareTo(right.nextReviewAt!);
            return byDue != 0 ? byDue : _byCreation(left, right);
          });

    final selected = due.take(practiceLimit).toList();
    final availableSlots = practiceLimit - selected.length;
    if (availableSlots == 0) return selected;

    final newLimit =
        availableSlots < newPhraseLimit ? availableSlots : newPhraseLimit;
    final newCards =
        library.where((card) => card.isNew).toList()..sort(_byCreation);
    selected.addAll(_selectGroupedNewCards(newCards, newLimit));
    return selected;
  }

  List<Flashcard> _selectGroupedNewCards(List<Flashcard> cards, int limit) {
    if (cards.isEmpty || limit == 0) return [];
    final groups = <String, List<Flashcard>>{};
    for (final card in cards) {
      final pattern = _normalizedPattern(card.pattern);
      if (pattern != null) groups.putIfAbsent(pattern, () => []).add(card);
    }
    if (groups.isEmpty) return cards.take(limit).toList();

    String? preferredPattern;
    var preferredSize = 0;
    for (final entry in groups.entries) {
      final usefulSize = entry.value.length.clamp(0, limit);
      if (usefulSize > preferredSize) {
        preferredPattern = entry.key;
        preferredSize = usefulSize;
      }
    }

    final matching =
        cards
            .where(
              (card) => _normalizedPattern(card.pattern) == preferredPattern,
            )
            .toList();
    final remaining =
        cards
            .where(
              (card) => _normalizedPattern(card.pattern) != preferredPattern,
            )
            .toList();
    return [...matching, ...remaining].take(limit).toList();
  }

  String? _normalizedPattern(String? pattern) {
    final value = pattern?.trim();
    return value == null || value.isEmpty ? null : value.toLowerCase();
  }

  int _byCreation(Flashcard left, Flashcard right) {
    final byDate = left.createdAt.compareTo(right.createdAt);
    if (byDate != 0) return byDate;
    return (left.id ?? 0).compareTo(right.id ?? 0);
  }
}
