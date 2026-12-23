import 'package:material_ui/material_ui.dart';

class QuizCategory {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final List<Color> colors;

  const QuizCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.colors,
  });

  Gradient get gradient => LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}

/// Per-category progress saved locally.
class CategoryProgress {
  int played;
  int answered;
  int correct;

  /// Games in this category finished with at least
  /// GameConstants.winAccuracy % correct.
  int wins;

  /// Games counted for wins (older games are left out).
  int rated;

  /// Best accuracy (0-100) per difficulty name.
  Map<String, int> best;

  CategoryProgress({
    this.played = 0,
    this.answered = 0,
    this.correct = 0,
    this.wins = 0,
    this.rated = 0,
    Map<String, int>? best,
  }) : best = best ?? {};

  double get accuracy => answered == 0 ? 0 : correct / answered;
  double get winRate => rated == 0 ? 0 : wins / rated;

  /// 0-3 stars from the best accuracy achieved on any level.
  int get stars {
    final top = best.values.fold<int>(0, (a, b) => a > b ? a : b);
    if (top >= 90) return 3;
    if (top >= 70) return 2;
    if (top >= 40) return 1;
    return 0;
  }

  Map<String, dynamic> toJson() =>
      {'p': played, 'a': answered, 'c': correct, 'w': wins, 'r': rated, 'b': best};

  factory CategoryProgress.fromJson(Map<String, dynamic> j) => CategoryProgress(
        played: j['p'] ?? 0,
        answered: j['a'] ?? 0,
        correct: j['c'] ?? 0,
        wins: j['w'] ?? 0,
        rated: j['r'] ?? 0,
        best: Map<String, int>.from(j['b'] ?? const {}),
      );
}
