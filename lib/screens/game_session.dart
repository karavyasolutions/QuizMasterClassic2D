import 'package:material_ui/material_ui.dart';

import '../ads/ads.dart';
import '../core/utils/nav.dart';
import '../models/game_mode.dart';
import '../models/question_model.dart';
import '../services/app_services.dart';
import 'results/result_screen.dart';

/// Score/streak bookkeeping shared by Quiz, True/False and Word Guess.
class GameSession {
  final GameConfig config;
  final List<Question> questions;
  final List<AnswerRecord> answers = [];
  int index = 0;
  int score = 0;
  int streak = 0;
  int bestStreak = 0;

  GameSession(this.config, this.questions);

  Question get current => questions[index];
  bool get isLast => index >= questions.length - 1;

  /// Records an answer. Returns points gained.
  int answer(String? given, {int secondsLeft = 0, int coinPenalty = 0}) {
    final q = current;
    final correct =
        given != null &&
        given.trim().toUpperCase() == q.correctAnswer.trim().toUpperCase();
    answers.add(AnswerRecord(q, given, correct));
    if (correct) {
      streak += 1;
      if (streak > bestStreak) bestStreak = streak;
      final pts = 10 * (q.difficulty.index + 1) + secondsLeft;
      score += pts;
      Services.settings.correct();
      return pts;
    }
    streak = 0;
    Services.settings.wrong();
    return 0;
  }

  /// Skipped questions are not counted in the result.
  void skip() => streak = 0;

  /// Saves the game and opens the result screen.
  Future<void> finish(BuildContext context) async {
    // Normal games give no coins (not per answer, not on completion).
    // Only the once-a-day Daily Challenge reward is granted here.
    var total = 0;
    String? note;
    if (config.mode == GameMode.daily) {
      final reward = Services.daily.complete(
        answers.where((a) => a.correct).length,
      );
      if (reward > 0) {
        total = reward;
        note = 'Daily Challenge reward';
      }
    }
    final result = GameResult(
      config: config,
      answers: List.of(answers),
      score: score,
      coinsEarned: total,
      bestStreak: bestStreak,
      bonusNote: note,
    );
    Services.player.recordGame(result);
    await Ads.onGameFinished();
    if (!context.mounted) return;
    Nav.replace(context, ResultScreen(result: result));
  }
}
