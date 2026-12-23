/// Question types supported by the shared question bank.
enum QuestionType { multipleChoice, trueFalse, wordGuess }

enum Difficulty { easy, medium, hard }

extension DifficultyX on Difficulty {
  String get label => switch (this) {
        Difficulty.easy => 'Easy',
        Difficulty.medium => 'Medium',
        Difficulty.hard => 'Hard',
      };

  /// Base coins awarded for a correct answer at this difficulty.
  int get coinReward => switch (this) {
        Difficulty.easy => 5,
        Difficulty.medium => 10,
        Difficulty.hard => 15,
      };

  /// Seconds allowed per timed question.
  int get seconds => switch (this) {
        Difficulty.easy => 25,
        Difficulty.medium => 20,
        Difficulty.hard => 15,
      };
}

/// Compact authoring format used by the offline question bank in
/// `lib/data/questions/`. Converted into [Question] by the repository,
/// which assigns ids and category.
class QuestionSeed {
  final QuestionType type;
  final Difficulty difficulty;

  /// Question text (MCQ), statement (True/False) or clue (Word Guess).
  final String text;

  /// MCQ: the correct option text. True/False: 'True' or 'False'.
  /// Word Guess: the answer word in UPPERCASE letters A-Z only.
  final String answer;

  /// MCQ only: the three wrong options.
  final List<String> wrong;
  final String hint;
  final String explanation;

  /// Multiple choice. [correct] first, then exactly three wrong options.
  const QuestionSeed.mcq(
    this.difficulty,
    this.text,
    String correct,
    this.wrong, {
    this.hint = '',
    this.explanation = '',
  })  : type = QuestionType.multipleChoice,
        answer = correct;

  /// True / False statement.
  const QuestionSeed.tf(
    this.difficulty,
    this.text,
    bool isTrue, {
    this.explanation = '',
  })  : type = QuestionType.trueFalse,
        answer = isTrue ? 'True' : 'False',
        wrong = const [],
        hint = '';

  /// Word guess: [word] uppercase A-Z, [clue] describes it without naming it.
  const QuestionSeed.word(
    this.difficulty,
    String word,
    String clue, {
    this.hint = '',
    this.explanation = '',
  })  : type = QuestionType.wordGuess,
        text = clue,
        answer = word,
        wrong = const [];
}

/// A fully resolved question used by every game mode.
class Question {
  final String id;
  final String categoryId;
  final String text;
  final QuestionType type;
  final Difficulty difficulty;
  final String correctAnswer;
  final List<String> options;
  final String hint;
  final String explanation;
  final int coinReward;

  const Question({
    required this.id,
    required this.categoryId,
    required this.text,
    required this.type,
    required this.difficulty,
    required this.correctAnswer,
    required this.options,
    required this.hint,
    required this.explanation,
    required this.coinReward,
  });

  factory Question.fromSeed(String categoryId, int index, QuestionSeed s) {
    final options = switch (s.type) {
      QuestionType.multipleChoice => [s.answer, ...s.wrong],
      QuestionType.trueFalse => const ['True', 'False'],
      QuestionType.wordGuess => const <String>[],
    };
    return Question(
      id: '$categoryId-${s.type.name}-$index',
      categoryId: categoryId,
      text: s.text,
      type: s.type,
      difficulty: s.difficulty,
      correctAnswer: s.answer,
      options: options,
      hint: s.hint,
      explanation: s.explanation,
      coinReward: s.difficulty.coinReward,
    );
  }

  bool get isTrueStatement => correctAnswer == 'True';
}
