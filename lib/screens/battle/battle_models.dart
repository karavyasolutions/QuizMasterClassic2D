import '../../models/game_mode.dart';
import '../../models/question_model.dart';

/// A battle participant. Kept independent of the UI so an online
/// implementation can later provide remote players through the same model.
class BattlePlayer {
  final String name;
  int score = 0;
  int correct = 0;
  BattlePlayer(this.name);
}

/// Answer source abstraction: today only local pass-and-play exists.
/// A future online mode would add another implementation.
enum BattleTransport { localPassAndPlay }

class BattleState {
  final List<BattlePlayer> players;
  final List<Question> questions;
  final BattleTransport transport;

  /// Settings the battle was started with (used for Rematch).
  final GameConfig config;
  int questionIndex = 0;
  int turn = 0; // index into players
  final Map<int, List<String?>> answers = {}; // question -> per-player answer

  BattleState(
    this.players,
    this.questions, {
    required this.config,
    this.transport = BattleTransport.localPassAndPlay,
  });

  Question get current => questions[questionIndex];
  BattlePlayer get currentPlayer => players[turn];
  bool get roundComplete => turn == players.length - 1;
  bool get isLastQuestion => questionIndex == questions.length - 1;
}
