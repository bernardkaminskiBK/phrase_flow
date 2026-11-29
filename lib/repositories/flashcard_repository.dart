import '../models/flashcard.dart';

abstract class FlashcardRepository {
  List<Flashcard> getAll();
}

class MockFlashcardRepository implements FlashcardRepository {
  const MockFlashcardRepository();
  static const _cards = <Flashcard>[
    Flashcard(
      hungarian: 'Nem tudom, hogyan magyarázzam el.',
      english: "I don't know how to explain it.",
    ),
    Flashcard(
      hungarian: 'Nem tudom, hogyan mondjam ezt angolul.',
      english: "I don't know how to say this in English.",
    ),
    Flashcard(
      hungarian: 'Nem tudom, hogyan kezdjem el.',
      english: "I don't know how to start.",
    ),
    Flashcard(
      hungarian: 'Nem tudom, hogyan oldjam meg ezt.',
      english: "I don't know how to solve this.",
    ),
    Flashcard(
      hungarian: 'Nem tudom, hogyan működik.',
      english: "I don't know how it works.",
    ),
    Flashcard(
      hungarian: 'Nem vagyok biztos benne, hogy értem.',
      english: "I'm not sure if I understand.",
    ),
    Flashcard(
      hungarian: 'Nem vagyok biztos benne, hogy működni fog.',
      english: "I'm not sure if it will work.",
    ),
    Flashcard(
      hungarian: 'Inkább itthon maradnék.',
      english: "I'd rather stay home.",
    ),
    Flashcard(
      hungarian: 'Inkább később csinálnám meg.',
      english: "I'd rather do it later.",
    ),
    Flashcard(
      hungarian: 'Amennyire tudom, működik.',
      english: 'As far as I know, it works.',
    ),
  ];
  @override
  List<Flashcard> getAll() => List.unmodifiable(_cards);
}
