import 'package:material_ui/material_ui.dart';

import '../core/utils/nav.dart';
import '../models/game_mode.dart';
import '../repositories/question_repository.dart';
import '../widgets/common.dart';
import 'battle/battle_models.dart';
import 'battle/battle_screen.dart';
import 'quiz/quiz_screen.dart';
import 'true_false/true_false_screen.dart';
import 'word_guess/word_guess_screen.dart';

/// Picks questions from the shared repository and opens the right screen.
class GameLauncher {
  GameLauncher._();

  static Future<void> start(
    BuildContext context,
    GameConfig config, {
    bool replace = false,
  }) async {
    final questions = QuestionRepository.instance.pick(
      categoryIds: config.categoryIds,
      type: config.mode.questionType,
      difficulty: config.difficulty,
      count: config.questionCount,
    );
    if (questions.isEmpty) {
      await showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          content: EmptyState(
            icon: Icons.inbox_rounded,
            title: 'No questions found',
            message: 'Try choosing more categories or another mode.',
          ),
        ),
      );
      return;
    }
    final page = switch (config.mode) {
      GameMode.wordGuess => WordGuessScreen(
        config: config,
        questions: questions,
      ),
      GameMode.trueFalse => TrueFalseScreen(
        config: config,
        questions: questions,
      ),
      _ => QuizScreen(config: config, questions: questions),
    };
    if (!context.mounted) return;
    replace ? await Nav.replace(context, page) : await Nav.push(context, page);
  }

  /// Two-player pass-and-play on this phone, using the same question
  /// source as single player. Supports MCQ and True/False questions.
  static Future<void> startBattle(
    BuildContext context,
    GameConfig config,
    String name1,
    String name2, {
    bool replace = false,
  }) async {
    final n1 = name1.trim().isEmpty ? 'Player 1' : name1.trim();
    var n2 = name2.trim().isEmpty ? 'Player 2' : name2.trim();
    if (n1 == n2) n2 = '$n2 (2)';
    final questions = QuestionRepository.instance.pick(
      categoryIds: config.categoryIds,
      type: config.mode.questionType,
      difficulty: config.difficulty,
      count: config.questionCount,
    );
    if (questions.isEmpty) return;
    final page = BattleScreen(
      state: BattleState(
        [BattlePlayer(n1), BattlePlayer(n2)],
        questions,
        config: config,
      ),
    );
    if (!context.mounted) return;
    replace ? await Nav.replace(context, page) : await Nav.push(context, page);
  }
}
