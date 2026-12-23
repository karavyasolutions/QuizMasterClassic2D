import 'dart:math';

import '../data/questions_data.dart';
import '../models/question_model.dart';

/// Scalable question access shared by every game mode.
///
/// Seeds are converted to [Question]s once, lazily, and cached.
class QuestionRepository {
  QuestionRepository._();
  static final instance = QuestionRepository._();

  final Map<String, List<Question>> _cache = {};

  List<Question> forCategory(String categoryId) {
    return _cache.putIfAbsent(categoryId, () {
      final seeds = questionBank[categoryId] ?? const <QuestionSeed>[];
      return [
        for (var i = 0; i < seeds.length; i++)
          Question.fromSeed(categoryId, i, seeds[i]),
      ];
    });
  }

  int countFor(String categoryId) => forCategory(categoryId).length;

  int countForType(String categoryId, QuestionType type,
          [Difficulty? difficulty]) =>
      forCategory(categoryId)
          .where((q) =>
              q.type == type &&
              (difficulty == null || q.difficulty == difficulty))
          .length;

  /// Picks [count] questions of [type] from [categoryIds], preferring the
  /// requested [difficulty]. If there are not enough questions at that level
  /// the nearest levels fill the gap. Categories are interleaved so that a
  /// multi-category game is evenly mixed. Options are shuffled.
  List<Question> pick({
    required List<String> categoryIds,
    required QuestionType type,
    required Difficulty difficulty,
    required int count,
    Random? random,
  }) {
    final rnd = random ?? Random();
    final pool = [
      for (final id in categoryIds)
        ...forCategory(id).where((q) => q.type == type)
    ];
    final order = _difficultyOrder(difficulty);
    final chosen = <Question>[];
    for (final level in order) {
      if (chosen.length >= count) break;
      final levelPool = pool.where((q) => q.difficulty == level).toList();
      final byCat = <String, List<Question>>{};
      for (final q in levelPool) {
        byCat.putIfAbsent(q.categoryId, () => []).add(q);
      }
      for (final list in byCat.values) {
        list.shuffle(rnd);
      }
      final cats = byCat.keys.toList()..shuffle(rnd);
      // Round-robin across categories.
      var added = true;
      while (chosen.length < count && added) {
        added = false;
        for (final c in cats) {
          final list = byCat[c]!;
          if (list.isNotEmpty && chosen.length < count) {
            chosen.add(list.removeLast());
            added = true;
          }
        }
      }
    }
    chosen.shuffle(rnd);
    return [for (final q in chosen) _shuffledOptions(q, rnd)];
  }

  /// Deterministic daily set: same 10 questions for everyone on a given day.
  List<Question> daily(String dayKey, List<String> categoryIds, int count) {
    final seed = dayKey.codeUnits.fold<int>(17, (a, b) => (a * 31 + b) & 0x7fffffff);
    final rnd = Random(seed);
    final cats = [...categoryIds]..shuffle(rnd);
    final result = <Question>[];
    const levels = [Difficulty.easy, Difficulty.medium, Difficulty.hard];
    for (var i = 0; result.length < count && i < cats.length * 3; i++) {
      final cat = cats[i % cats.length];
      final level = levels[(i ~/ 4).clamp(0, 2)];
      final options = forCategory(cat)
          .where((q) =>
              q.type == QuestionType.multipleChoice && q.difficulty == level)
          .toList();
      if (options.isEmpty) continue;
      final q = options[rnd.nextInt(options.length)];
      if (result.any((r) => r.id == q.id)) continue;
      result.add(_shuffledOptions(q, rnd));
    }
    return result;
  }

  List<Difficulty> _difficultyOrder(Difficulty d) => switch (d) {
        Difficulty.easy => const [Difficulty.easy, Difficulty.medium, Difficulty.hard],
        Difficulty.medium => const [Difficulty.medium, Difficulty.easy, Difficulty.hard],
        Difficulty.hard => const [Difficulty.hard, Difficulty.medium, Difficulty.easy],
      };

  Question _shuffledOptions(Question q, Random rnd) {
    if (q.type != QuestionType.multipleChoice) return q;
    final opts = [...q.options]..shuffle(rnd);
    return Question(
      id: q.id,
      categoryId: q.categoryId,
      text: q.text,
      type: q.type,
      difficulty: q.difficulty,
      correctAnswer: q.correctAnswer,
      options: opts,
      hint: q.hint,
      explanation: q.explanation,
      coinReward: q.coinReward,
    );
  }
}
