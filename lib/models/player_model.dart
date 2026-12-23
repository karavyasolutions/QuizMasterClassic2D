/// Games / answers / wins for one slice of play (a mode or a difficulty).
class GroupStats {
  int games;
  int answered;
  int correct;
  int wins;

  GroupStats({this.games = 0, this.answered = 0, this.correct = 0, this.wins = 0});

  double get accuracy => answered == 0 ? 0 : correct / answered;
  double get winRate => games == 0 ? 0 : wins / games;

  void add(int answered, int correct, bool win) {
    games += 1;
    this.answered += answered;
    this.correct += correct;
    if (win) wins += 1;
  }

  Map<String, dynamic> toJson() => {'g': games, 'a': answered, 'c': correct, 'w': wins};

  factory GroupStats.fromJson(Map<String, dynamic> j) => GroupStats(
      games: j['g'] ?? 0, answered: j['a'] ?? 0, correct: j['c'] ?? 0, wins: j['w'] ?? 0);
}

Map<String, GroupStats> _groupsFromJson(Object? j) => j is Map
    ? {
        for (final e in j.entries)
          e.key as String: GroupStats.fromJson(Map<String, dynamic>.from(e.value as Map))
      }
    : {};

/// Lifetime stats of the local player.
class PlayerStats {
  int gamesPlayed;
  int questionsAnswered;
  int correctAnswers;
  int totalScore;
  int bestStreak;
  int dailyChallengesCompleted;
  int wordsGuessed;
  int battlesPlayed;
  int perfectGames;
  int gamesWon;

  /// Keyed by GameMode name.
  final Map<String, GroupStats> byMode;

  /// Keyed by Difficulty name.
  final Map<String, GroupStats> byDifficulty;

  PlayerStats({
    this.gamesPlayed = 0,
    this.questionsAnswered = 0,
    this.correctAnswers = 0,
    this.totalScore = 0,
    this.bestStreak = 0,
    this.dailyChallengesCompleted = 0,
    this.wordsGuessed = 0,
    this.battlesPlayed = 0,
    this.perfectGames = 0,
    this.gamesWon = 0,
    Map<String, GroupStats>? byMode,
    Map<String, GroupStats>? byDifficulty,
  })  : byMode = byMode ?? {},
        byDifficulty = byDifficulty ?? {};

  double get accuracy =>
      questionsAnswered == 0 ? 0 : correctAnswers / questionsAnswered;

  /// Games counted for wins (games played before win tracking existed
  /// are left out).
  int get ratedGames => byMode.values.fold(0, (a, g) => a + g.games);
  double get winRate => ratedGames == 0 ? 0 : gamesWon / ratedGames;

  Map<String, dynamic> toJson() => {
        'gp': gamesPlayed,
        'qa': questionsAnswered,
        'ca': correctAnswers,
        'ts': totalScore,
        'bs': bestStreak,
        'dc': dailyChallengesCompleted,
        'wg': wordsGuessed,
        'bp': battlesPlayed,
        'pg': perfectGames,
        'gw': gamesWon,
        'bm': {for (final e in byMode.entries) e.key: e.value.toJson()},
        'bd': {for (final e in byDifficulty.entries) e.key: e.value.toJson()},
      };

  factory PlayerStats.fromJson(Map<String, dynamic> j) => PlayerStats(
        gamesPlayed: j['gp'] ?? 0,
        questionsAnswered: j['qa'] ?? 0,
        correctAnswers: j['ca'] ?? 0,
        totalScore: j['ts'] ?? 0,
        bestStreak: j['bs'] ?? 0,
        dailyChallengesCompleted: j['dc'] ?? 0,
        wordsGuessed: j['wg'] ?? 0,
        battlesPlayed: j['bp'] ?? 0,
        perfectGames: j['pg'] ?? 0,
        gamesWon: j['gw'] ?? 0,
        byMode: _groupsFromJson(j['bm']),
        byDifficulty: _groupsFromJson(j['bd']),
      );
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final int target;
  final int Function(PlayerStats s) progress;

  const Achievement(
      this.id, this.title, this.description, this.target, this.progress);
}
