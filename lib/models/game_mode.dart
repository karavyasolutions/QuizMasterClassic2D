import 'package:material_ui/material_ui.dart';

import 'question_model.dart';

enum GameMode { category, wordGuess, trueFalse, daily, mixed, battle }

extension GameModeX on GameMode {
  String get title => switch (this) {
        GameMode.category => 'Category Quiz',
        GameMode.wordGuess => 'Word Guess',
        GameMode.trueFalse => 'True or False',
        GameMode.daily => 'Daily Challenge',
        GameMode.mixed => 'Mixed Categories',
        GameMode.battle => 'Battle Mode',
      };

  IconData get icon => switch (this) {
        GameMode.category => Icons.quiz_rounded,
        GameMode.wordGuess => Icons.abc_rounded,
        GameMode.trueFalse => Icons.rule_rounded,
        GameMode.daily => Icons.local_fire_department_rounded,
        GameMode.mixed => Icons.shuffle_rounded,
        GameMode.battle => Icons.sports_kabaddi_rounded,
      };

  QuestionType get questionType => switch (this) {
        GameMode.wordGuess => QuestionType.wordGuess,
        GameMode.trueFalse => QuestionType.trueFalse,
        _ => QuestionType.multipleChoice,
      };
}

/// Everything a game screen needs to start.
class GameConfig {
  final GameMode mode;
  final List<String> categoryIds;
  final Difficulty difficulty;
  final int questionCount;

  const GameConfig({
    required this.mode,
    required this.categoryIds,
    required this.difficulty,
    required this.questionCount,
  });
}

/// One answered question, for results and review.
class AnswerRecord {
  final Question question;
  final String? given; // null = timed out / skipped
  final bool correct;

  const AnswerRecord(this.question, this.given, this.correct);
}

/// Outcome passed to the result screen.
class GameResult {
  final GameConfig config;
  final List<AnswerRecord> answers;
  final int score;
  final int coinsEarned;
  final int bestStreak;
  final String? bonusNote;

  const GameResult({
    required this.config,
    required this.answers,
    required this.score,
    required this.coinsEarned,
    required this.bestStreak,
    this.bonusNote,
  });

  int get correct => answers.where((a) => a.correct).length;
  int get total => answers.length;
  int get accuracy => total == 0 ? 0 : (correct * 100 / total).round();
  int get stars => accuracy >= 90 ? 3 : accuracy >= 70 ? 2 : accuracy >= 40 ? 1 : 0;
}
