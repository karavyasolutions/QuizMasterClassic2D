import 'package:flutter/foundation.dart';

import '../core/constants/game_constants.dart';
import '../core/utils/date_utils.dart';
import '../models/category_model.dart';
import '../models/game_mode.dart';
import '../models/player_model.dart';
import 'coin_service.dart';
import 'storage_service.dart';

/// Player profile, stats, category progress, login streak and achievements.
class PlayerService extends ChangeNotifier {
  static const avatars = ['🦉', '🦊', '🐼', '🐯', '🦁', '🐸', '🐵', '🦄', '🐧', '🐨', '🚀', '🧠'];

  static final achievements = <Achievement>[
    Achievement('first_game', 'First Steps', 'Finish your first game', 1,
        (s) => s.gamesPlayed),
    Achievement('games_25', 'Regular', 'Finish 25 games', 25, (s) => s.gamesPlayed),
    Achievement('correct_100', 'Sharp Mind', 'Answer 100 questions correctly',
        100, (s) => s.correctAnswers),
    Achievement('correct_500', 'Quiz Master', 'Answer 500 questions correctly',
        500, (s) => s.correctAnswers),
    Achievement('streak_10', 'On Fire', 'Get 10 correct answers in a row', 10,
        (s) => s.bestStreak),
    Achievement('perfect_1', 'Flawless', 'Score 100% in a game', 1,
        (s) => s.perfectGames),
    Achievement('daily_7', 'Daily Devotee', 'Complete 7 daily challenges', 7,
        (s) => s.dailyChallengesCompleted),
    Achievement('words_50', 'Wordsmith', 'Guess 50 words', 50, (s) => s.wordsGuessed),
    Achievement('battle_5', 'Challenger', 'Play 5 battles', 5, (s) => s.battlesPlayed),
  ];

  final StorageService _store;
  final CoinService _coins;

  late String _name;
  late int _avatar;
  late PlayerStats _stats;
  final Map<String, CategoryProgress> _progress = {};

  PlayerService(this._store, this._coins) {
    _load();
  }

  String get name => _name;
  String get avatar => avatars[_avatar % avatars.length];
  int get avatarIndex => _avatar;
  PlayerStats get stats => _stats;
  int get loginStreak => _store.getInt('player.loginStreak');
  int get level => 1 + _stats.totalScore ~/ 500;
  double get levelProgress => (_stats.totalScore % 500) / 500;

  CategoryProgress progressFor(String categoryId) =>
      _progress[categoryId] ?? CategoryProgress();

  int get unlockedAchievements =>
      achievements.where((a) => a.progress(_stats) >= a.target).length;

  void _load() {
    _name = _store.getString('player.name') ?? 'Player';
    _avatar = _store.getInt('player.avatar');
    final s = _store.getJson('player.stats');
    _stats = s is Map ? PlayerStats.fromJson(Map<String, dynamic>.from(s)) : PlayerStats();
    _progress.clear();
    final p = _store.getJson('player.progress');
    if (p is Map) {
      p.forEach((k, v) => _progress[k as String] =
          CategoryProgress.fromJson(Map<String, dynamic>.from(v)));
    }
  }

  Future<void> setProfile(String name, int avatar) async {
    final trimmed = name.trim();
    _name = trimmed.isEmpty ? 'Player' : trimmed;
    _avatar = avatar;
    await _store.setString('player.name', _name);
    await _store.setInt('player.avatar', _avatar);
    notifyListeners();
  }

  /// Grants the once-per-day login reward. Returns coins granted, or null if
  /// already claimed today.
  int? claimDailyLogin() {
    final today = DayUtils.today();
    final last = _store.getString('player.lastLogin');
    if (last == today) return null;
    final streak = last == DayUtils.yesterday() ? loginStreak + 1 : 1;
    _store.setInt('player.loginStreak', streak);
    _store.setString('player.lastLogin', today);
    final bonus = GameConstants.dailyLoginStreakBonus *
        ((streak - 1).clamp(0, GameConstants.dailyLoginStreakCap));
    final reward = GameConstants.dailyLoginReward + bonus;
    _coins.earn(reward, 'Daily login reward (day $streak)');
    notifyListeners();
    return reward;
  }

  /// Records a finished single-player game: overall stats, per-mode and
  /// per-difficulty breakdowns and per-category progress (with wins).
  void recordGame(GameResult r) {
    _stats
      ..gamesPlayed += 1
      ..questionsAnswered += r.total
      ..correctAnswers += r.correct
      ..totalScore += r.score;
    if (r.bestStreak > _stats.bestStreak) _stats.bestStreak = r.bestStreak;
    if (r.total > 0 && r.correct == r.total) _stats.perfectGames += 1;
    if (r.config.mode == GameMode.wordGuess) _stats.wordsGuessed += r.correct;
    if (r.config.mode == GameMode.daily) _stats.dailyChallengesCompleted += 1;
    bool isWin(int correct, int total) =>
        total > 0 && correct * 100 >= GameConstants.winAccuracy * total;
    final won = isWin(r.correct, r.total);
    if (won) _stats.gamesWon += 1;
    _stats.byMode
        .putIfAbsent(r.config.mode.name, () => GroupStats())
        .add(r.total, r.correct, won);
    _stats.byDifficulty
        .putIfAbsent(r.config.difficulty.name, () => GroupStats())
        .add(r.total, r.correct, won);

    // Per-category progress.
    final byCat = <String, List<AnswerRecord>>{};
    for (final a in r.answers) {
      byCat.putIfAbsent(a.question.categoryId, () => []).add(a);
    }
    byCat.forEach((cat, list) {
      final p = _progress.putIfAbsent(cat, () => CategoryProgress());
      p.played += 1;
      p.answered += list.length;
      final c = list.where((a) => a.correct).length;
      p.correct += c;
      p.rated += 1;
      if (isWin(c, list.length)) p.wins += 1;
      final acc = (c * 100 / list.length).round();
      final key = r.config.difficulty.name;
      if (acc > (p.best[key] ?? 0)) p.best[key] = acc;
    });

    _save();
    notifyListeners();
  }

  void recordBattle() {
    _stats.battlesPlayed += 1;
    _save();
    notifyListeners();
  }

  void _save() {
    _store.setJson('player.stats', _stats.toJson());
    _store.setJson('player.progress',
        {for (final e in _progress.entries) e.key: e.value.toJson()});
  }

  void reload() {
    _load();
    notifyListeners();
  }
}
