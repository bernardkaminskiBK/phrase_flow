import 'package:flutter/foundation.dart';
import '../models/flashcard.dart';
import '../repositories/flashcard_repository.dart';

class PracticeSession extends ChangeNotifier {
  PracticeSession(this._repository) {
    restart();
  }
  final FlashcardRepository _repository;
  final List<Flashcard> _queue = [];
  late int _totalCards;
  int _completed = 0;
  int _attempts = 0;
  bool _revealed = false;

  Flashcard? get currentCard => _queue.isEmpty ? null : _queue.first;
  int get totalCards => _totalCards;
  int get completedCards => _completed;
  int get totalAttempts => _attempts;
  bool get isRevealed => _revealed;
  bool get isComplete => _queue.isEmpty;
  double get progress => _totalCards == 0 ? 0 : _completed / _totalCards;

  void reveal() {
    if (isComplete || _revealed) return;
    _revealed = true;
    notifyListeners();
  }

  void markAgain() {
    if (!_canAnswer) return;
    _attempts++;
    _queue.add(_queue.removeAt(0));
    _revealed = false;
    notifyListeners();
  }

  void markGotIt() {
    if (!_canAnswer) return;
    _attempts++;
    _completed++;
    _queue.removeAt(0);
    _revealed = false;
    notifyListeners();
  }

  void restart() {
    _queue
      ..clear()
      ..addAll(_repository.getAll());
    _totalCards = _queue.length;
    _completed = 0;
    _attempts = 0;
    _revealed = false;
    notifyListeners();
  }

  bool get _canAnswer => !isComplete && _revealed;
}
