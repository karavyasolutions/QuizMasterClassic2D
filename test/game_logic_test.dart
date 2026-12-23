import 'package:flutter_test/flutter_test.dart';
import 'package:quizverse/core/constants/game_constants.dart';
import 'package:quizverse/data/categories_data.dart';
import 'package:quizverse/data/questions_data.dart';
import 'package:quizverse/models/question_model.dart';
import 'package:quizverse/repositories/question_repository.dart';
import 'package:quizverse/services/app_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final repo = QuestionRepository.instance;

  test('every category has a question bank', () {
    for (final c in allCategories) {
      expect(questionBank.containsKey(c.id), isTrue, reason: c.id);
    }
    expect(allCategories.map((c) => c.id).toSet().length, allCategories.length);
  });

  test('every category has 720 questions: 300 Word Guess, 300 MCQ, 120 T/F', () {
    for (final c in allCategories) {
      final qs = repo.forCategory(c.id);
      expect(qs.length, 720, reason: c.id);
      int n(QuestionType t, [Difficulty? d]) =>
          qs.where((q) => q.type == t && (d == null || q.difficulty == d)).length;
      expect(n(QuestionType.wordGuess), 300, reason: c.id);
      expect(n(QuestionType.multipleChoice), 300, reason: c.id);
      expect(n(QuestionType.trueFalse), 120, reason: c.id);
      for (final d in Difficulty.values) {
        expect(n(QuestionType.wordGuess, d), 100, reason: '${c.id} ${d.name}');
        expect(n(QuestionType.multipleChoice, d), 100, reason: '${c.id} ${d.name}');
      }
    }
  });

  test('question ids are unique', () {
    final ids = [for (final c in allCategories) ...repo.forCategory(c.id).map((q) => q.id)];
    expect(ids.toSet().length, ids.length);
  });

  test('every category has every type at every difficulty', () {
    for (final c in allCategories) {
      for (final t in QuestionType.values) {
        for (final d in Difficulty.values) {
          expect(repo.countForType(c.id, t, d), greaterThan(0),
              reason: '${c.id} ${t.name} ${d.name}');
        }
      }
    }
  });

  test('questions are well formed', () {
    final word = RegExp(r'^[A-Z]{4,10}$');
    for (final c in allCategories) {
      for (final q in repo.forCategory(c.id)) {
        switch (q.type) {
          case QuestionType.multipleChoice:
            expect(q.options.length, 4, reason: q.id);
            expect(q.options.toSet().length, 4, reason: q.id);
            expect(q.options, contains(q.correctAnswer), reason: q.id);
          case QuestionType.trueFalse:
            expect(['True', 'False'], contains(q.correctAnswer), reason: q.id);
          case QuestionType.wordGuess:
            expect(word.hasMatch(q.correctAnswer), isTrue, reason: q.id);
            expect(q.text.toUpperCase().contains(q.correctAnswer), isFalse,
                reason: q.id);
        }
      }
    }
  });

  test('pick returns the requested count for one category, 30 T/F', () {
    final qs = repo.pick(
        categoryIds: ['mathematics'],
        type: QuestionType.trueFalse,
        difficulty: Difficulty.hard,
        count: 30);
    expect(qs.length, 30);
    expect(qs.map((q) => q.id).toSet().length, 30);
    expect(qs.every((q) => q.categoryId == 'mathematics'), isTrue);
  });

  test('pick mixes multiple categories and prefers the difficulty', () {
    final ids = ['history', 'sports', 'music'];
    final qs = repo.pick(
        categoryIds: ids,
        type: QuestionType.multipleChoice,
        difficulty: Difficulty.medium,
        count: 20);
    expect(qs.length, 20);
    expect(qs.map((q) => q.categoryId).toSet(), ids.toSet());
    expect(qs.every((q) => q.difficulty == Difficulty.medium), isTrue);
  });

  test('daily set is deterministic and has 10 questions', () {
    final ids = allCategories.map((c) => c.id).toList();
    final a = repo.daily('2026-12-22', ids, 10).map((q) => q.id).toList();
    final b = repo.daily('2026-12-22', ids, 10).map((q) => q.id).toList();
    expect(a.length, 10);
    expect(a, b);
    expect(a.toSet().length, 10);
  });

  group('coins', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Services.init();
    });

    test('starting balance and no negative balance', () {
      expect(Services.coins.balance, GameConstants.startingCoins);
      expect(Services.coins.spend(GameConstants.startingCoins + 1, 'x'), isFalse);
      expect(Services.coins.balance, GameConstants.startingCoins);
      expect(Services.coins.spend(10, 'hint'), isTrue);
      expect(Services.coins.balance, GameConstants.startingCoins - 10);
      expect(Services.coins.history.first.amount, -10);
    });

    test('daily login reward only once per day', () {
      expect(Services.player.claimDailyLogin(), isNotNull);
      expect(Services.player.claimDailyLogin(), isNull);
    });

    test('spin limit per day', () {
      for (var i = 0; i < GameConstants.spinsPerDay; i++) {
        expect(Services.spin.recordSpin(10), isTrue);
      }
      expect(Services.spin.recordSpin(10), isFalse);
    });
  });
}
