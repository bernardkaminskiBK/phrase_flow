import 'package:flutter/foundation.dart';

import '../models/daily_session.dart';
import '../models/flashcard.dart';
import '../repositories/daily_session_repository.dart';
import '../repositories/flashcard_repository.dart';
import 'daily_session_generator.dart';
import 'practice_config.dart';

class PracticeSession extends ChangeNotifier {
  PracticeSession({
    required FlashcardRepository flashcards,
    required DailySessionRepository sessions,
    DailySessionGenerator generator = const DailySessionGenerator(),
    DateTime Function()? now,
  }) : _flashcards = flashcards,
       _sessions = sessions,
       _generator = generator,
       _now = now ?? DateTime.now;

  final FlashcardRepository _flashcards;
  final DailySessionRepository _sessions;
  final DailySessionGenerator _generator;
  final DateTime Function() _now;

  final List<Flashcard> _queue = [];
  DailySession? _dailySession;
  DailySession? _completedSessionBeforeReplay;
  bool _isBonusReplay = false;
  bool _isLoading = true;
  bool _isRevealed = false;
  bool _isSaving = false;
  bool _needsSessionChoice = false;
  String? _errorMessage;

  Flashcard? get currentCard => _queue.isEmpty ? null : _queue.first;
  int get totalCards => _dailySession?.selectedIds.length ?? 0;
  int get completedCards => _dailySession?.completedIds.length ?? 0;
  int get totalAttempts => _dailySession?.totalAttempts ?? 0;
  bool get isLoading => _isLoading;
  bool get isRevealed => _isRevealed;
  bool get needsSessionChoice => _needsSessionChoice;
  bool get isComplete => _dailySession?.isComplete ?? false;
  bool get isEmptySession => _dailySession != null && totalCards == 0;
  String? get errorMessage => _errorMessage;
  double get progress => totalCards == 0 ? 0 : completedCards / totalCards;

  Future<void> initialize() => refreshForToday(force: true);

  Future<void> refreshForToday({bool force = false}) async {
    final today = _dateKey(_now());
    if (!force && _dailySession?.date == today) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      var session = await _sessions.getForDate(today);
      if (session == null) {
        _dailySession = null;
        _queue.clear();
        _needsSessionChoice = true;
        return;
      }
      _needsSessionChoice = false;
      _dailySession = session;
      _completedSessionBeforeReplay = null;
      _isBonusReplay = false;
      _queue
        ..clear()
        ..addAll(await _flashcards.getByIds(session.queueIds));
      final existingQueueIds = _queue.map((card) => card.id!).toSet();
      final missingIds =
          session.queueIds
              .where((id) => !existingQueueIds.contains(id))
              .toSet();
      if (missingIds.isNotEmpty) {
        session = _withoutIds(session, missingIds);
        _dailySession = session;
        await _sessions.save(session);
      }
      _isRevealed = false;
    } catch (_) {
      _errorMessage = 'Could not load today’s practice session.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createTodaySession(int practiceLimit) async {
    if (!_needsSessionChoice ||
        (practiceLimit != quickPracticeLimit &&
            practiceLimit != dailyPracticeLimit)) {
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      final library = await _flashcards.getAll();
      final isInitialSession = !await _sessions.hasAnySession();
      final selected = _generator.generate(
        library: library,
        now: _now(),
        isInitialSession: isInitialSession,
        practiceLimit: practiceLimit,
        newPhraseLimit:
            practiceLimit == quickPracticeLimit
                ? quickNewPhraseLimit
                : dailyNewPhraseLimit,
      );
      final ids = selected.map((card) => card.id!).toList();
      final session = DailySession(
        date: _dateKey(_now()),
        selectedIds: ids,
        queueIds: [...ids],
        completedIds: const [],
        isComplete: ids.isEmpty,
      );
      await _sessions.save(session);
      _dailySession = session;
      _queue
        ..clear()
        ..addAll(selected);
      _needsSessionChoice = false;
      _isRevealed = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reveal() {
    if (isComplete || _isRevealed || _isSaving) return;
    _isRevealed = true;
    notifyListeners();
  }

  Future<void> markAgain() async {
    if (!_canAnswer) return;
    _isSaving = true;
    final card = _queue.removeAt(0);
    _queue.add(card);
    _dailySession = _dailySession!.copyWith(
      queueIds: _queue.map((item) => item.id!).toList(),
      incorrectAttempts: _dailySession!.incorrectAttempts + 1,
    );
    _isRevealed = false;
    notifyListeners();
    try {
      if (!_isBonusReplay) {
        await _flashcards.recordIncorrect(card.id!);
        await _sessions.save(_dailySession!);
      }
    } finally {
      _isSaving = false;
    }
  }

  Future<void> markGotIt() async {
    if (!_canAnswer) return;
    _isSaving = true;
    final card = _queue.removeAt(0);
    final completedIds = [..._dailySession!.completedIds, card.id!];
    _dailySession = _dailySession!.copyWith(
      queueIds: _queue.map((item) => item.id!).toList(),
      completedIds: completedIds,
      correctAttempts: _dailySession!.correctAttempts + 1,
      isComplete: completedIds.length == totalCards,
    );
    _isRevealed = false;
    notifyListeners();
    final now = _now();
    final nextReview = DateTime(now.year, now.month, now.day + 1);
    try {
      if (!_isBonusReplay) {
        await _flashcards.recordCorrect(card.id!, now, nextReview);
        await _sessions.save(_dailySession!);
      }
    } finally {
      _isSaving = false;
    }
  }

  Future<void> removeDeletedCard(int id) async {
    final session = _dailySession;
    if (session == null || !session.selectedIds.contains(id)) return;
    _queue.removeWhere((card) => card.id == id);
    _dailySession = _withoutIds(session, {id});
    _isRevealed = false;
    notifyListeners();
    if (_isBonusReplay && _completedSessionBeforeReplay != null) {
      _completedSessionBeforeReplay = _withoutIds(
        _completedSessionBeforeReplay!,
        {id},
      );
      await _sessions.save(_completedSessionBeforeReplay!);
    } else {
      await _sessions.save(_dailySession!);
    }
  }

  Future<void> startBonusReplay() async {
    final session = _dailySession;
    if (session == null || !session.isComplete || session.selectedIds.isEmpty) {
      return;
    }
    _isLoading = true;
    notifyListeners();
    final cards = await _flashcards.getByIds(session.selectedIds);
    final ids = cards.map((card) => card.id!).toList();
    _completedSessionBeforeReplay ??= session;
    _isBonusReplay = true;
    _queue
      ..clear()
      ..addAll(cards);
    _dailySession = DailySession(
      date: session.date,
      selectedIds: ids,
      queueIds: [...ids],
      completedIds: const [],
    );
    _isRevealed = false;
    _isLoading = false;
    notifyListeners();
  }

  void updateEditedCard(Flashcard phrase) {
    final index = _queue.indexWhere((card) => card.id == phrase.id);
    if (index == -1) return;
    _queue[index] = phrase;
    notifyListeners();
  }

  DailySession _withoutIds(DailySession session, Set<int> ids) {
    final selected =
        session.selectedIds.where((id) => !ids.contains(id)).toList();
    final queue = session.queueIds.where((id) => !ids.contains(id)).toList();
    final completed =
        session.completedIds.where((id) => !ids.contains(id)).toList();
    return DailySession(
      date: session.date,
      selectedIds: selected,
      queueIds: queue,
      completedIds: completed,
      correctAttempts: session.correctAttempts,
      incorrectAttempts: session.incorrectAttempts,
      isComplete: queue.isEmpty,
    );
  }

  bool get _canAnswer => !isComplete && _isRevealed && !_isSaving;

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
