import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/flashcard.dart';
import '../repositories/flashcard_repository.dart';

enum PracticeKind { learning, review }

enum PracticeType { speaking, writing }

class PracticeSession extends ChangeNotifier {
  PracticeSession({required FlashcardRepository flashcards})
    : _flashcards = flashcards;

  final FlashcardRepository _flashcards;
  final List<Flashcard> _library = [];
  final List<Flashcard> _queue = [];
  final List<Flashcard> _sessionCards = [];
  bool _isLoading = true;
  bool _isRevealed = false;
  bool _isComplete = false;
  String? _errorMessage;
  PracticeKind? _kind;
  PracticeType _type = PracticeType.speaking;
  int _completed = 0;
  int _attempts = 0;
  int _again = 0;

  List<Flashcard> get library => List.unmodifiable(_library);
  List<Flashcard> get learning =>
      _library.where((card) => card.group == PhraseGroup.learning).toList();
  List<Flashcard> get unassigned =>
      _library.where((card) => card.group == PhraseGroup.unassigned).toList();
  int count(PhraseGroup group) =>
      _library.where((card) => card.group == group).length;
  Flashcard? get currentCard => _queue.isEmpty ? null : _queue.first;
  List<Flashcard> get sessionCards => List.unmodifiable(_sessionCards);
  bool get isLoading => _isLoading;
  bool get isRevealed => _isRevealed;
  bool get isComplete => _isComplete;
  bool get isPracticing => _kind != null && !_isComplete;
  String? get errorMessage => _errorMessage;
  PracticeKind? get kind => _kind;
  PracticeType get type => _type;
  int get totalCards => _sessionCards.length;
  int get completedCards => _completed;
  int get totalAttempts => _attempts;
  int get againCount => _again;
  double get progress => totalCards == 0 ? 0 : _completed / totalCards;

  Future<void> initialize() => refresh();

  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _library
        ..clear()
        ..addAll(await _flashcards.getAll());
    } catch (_) {
      _errorMessage = 'Could not load your phrase library.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> moveToGroup(int id, PhraseGroup group) async {
    if (group == PhraseGroup.learning &&
        count(PhraseGroup.learning) >= 5 &&
        _find(id)?.group != PhraseGroup.learning) {
      return false;
    }
    await _setGroup(id, group);
    notifyListeners();
    return true;
  }

  Future<void> swapLearning(int learningId, int unassignedId) async {
    await _setGroup(learningId, PhraseGroup.unassigned);
    await _setGroup(unassignedId, PhraseGroup.learning);
    notifyListeners();
  }

  Future<void> autoFill({bool random = false}) async {
    final available = [...unassigned];
    if (random) available.shuffle();
    final freeSlots = 5 - count(PhraseGroup.learning);
    for (final card in available.take(freeSlots)) {
      await _setGroup(card.id!, PhraseGroup.learning);
    }
    notifyListeners();
  }

  void start(PracticeKind kind, PracticeType type) {
    final cards =
        _library.where((card) {
          return card.group ==
              (kind == PracticeKind.learning
                  ? PhraseGroup.learning
                  : PhraseGroup.review);
        }).toList();
    if (kind == PracticeKind.review) cards.shuffle(Random());
    _sessionCards
      ..clear()
      ..addAll(cards.take(5));
    _queue
      ..clear()
      ..addAll(_sessionCards);
    _kind = kind;
    _type = type;
    _completed = 0;
    _attempts = 0;
    _again = 0;
    _isRevealed = false;
    _isComplete = _queue.isEmpty;
    notifyListeners();
  }

  void reveal() {
    if (!isPracticing) return;
    _isRevealed = true;
    notifyListeners();
  }

  Future<bool> checkWriting(String answer) async {
    if (!isPracticing || answer.trim().isEmpty) return false;
    _attempts++;
    final correct = _normalize(answer) == _normalize(currentCard!.english);
    if (correct) {
      _isRevealed = true;
    } else {
      _again++;
      await _flashcards.recordIncorrect(currentCard!.id!);
    }
    notifyListeners();
    return correct;
  }

  Future<void> markAgain() async {
    if (!isPracticing || !_isRevealed) return;
    final card = _queue.removeAt(0);
    _queue.add(card);
    _attempts++;
    _again++;
    _isRevealed = false;
    await _flashcards.recordIncorrect(card.id!);
    notifyListeners();
  }

  Future<void> markGotIt() async {
    if (!isPracticing || !_isRevealed) return;
    final card = _queue.removeAt(0);
    _completed++;
    if (_type == PracticeType.speaking) _attempts++;
    _isRevealed = false;
    await _flashcards.recordCorrect(card.id!, DateTime.now(), DateTime.now());
    if (_queue.isEmpty) {
      _isComplete = true;
      await _flashcards.recordCompletedSession();
    }
    notifyListeners();
  }

  Future<bool> saveResults(Map<int, PhraseGroup> groups) async {
    final projectedLearning =
        _library.where((card) {
          return (groups[card.id] ?? card.group) == PhraseGroup.learning;
        }).length;
    if (projectedLearning > 5) return false;
    for (final entry in groups.entries) {
      await _setGroup(entry.key, entry.value);
    }
    endSession();
    return true;
  }

  void repeat() {
    final currentKind = _kind;
    final currentType = _type;
    if (currentKind != null) start(currentKind, currentType);
  }

  void endSession() {
    _kind = null;
    _queue.clear();
    _sessionCards.clear();
    _isComplete = false;
    _isRevealed = false;
    notifyListeners();
  }

  void updateEditedCard(Flashcard phrase) {
    final index = _library.indexWhere((card) => card.id == phrase.id);
    if (index != -1) _library[index] = phrase;
    for (var i = 0; i < _queue.length; i++) {
      if (_queue[i].id == phrase.id) _queue[i] = phrase;
    }
    notifyListeners();
  }

  Future<void> removeDeletedCard(int id) async {
    _library.removeWhere((card) => card.id == id);
    _queue.removeWhere((card) => card.id == id);
    _sessionCards.removeWhere((card) => card.id == id);
    notifyListeners();
  }

  Flashcard? _find(int id) {
    for (final card in _library) {
      if (card.id == id) return card;
    }
    return null;
  }

  Future<void> _setGroup(int id, PhraseGroup group) async {
    final index = _library.indexWhere((card) => card.id == id);
    if (index == -1) return;
    await _flashcards.updateGroup(id, group);
    _library[index] = _library[index].copyWith(group: group);
  }

  String _normalize(String value) =>
      value
          .toLowerCase()
          .replaceAll(RegExp("[’‘']"), '')
          .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
}
