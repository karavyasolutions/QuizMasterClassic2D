import 'package:flutter/foundation.dart';

import '../core/constants/game_constants.dart';
import '../core/utils/date_utils.dart';
import '../models/question_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/question_repository.dart';
import 'coin_service.dart';
import 'storage_service.dart';

/// One 10-question multi-category challenge per day; reward claimable once.
class DailyChallengeService extends ChangeNotifier {
  final StorageService _store;
  final CoinService _coins;

  DailyChallengeService(this._store, this._coins);

  bool get completedToday =>
      _store.getString('daily.lastCompleted') == DayUtils.today();

  int get streak {
    final last = _store.getString('daily.lastCompleted');
    if (last == DayUtils.today() || last == DayUtils.yesterday()) {
      return _store.getInt('daily.streak');
    }
    return 0;
  }

  int get lastScore => _store.getInt('daily.lastScore');

  List<Question> todaysQuestions() => QuestionRepository.instance.daily(
        DayUtils.today(),
        CategoryRepository.instance.allIds,
        GameConstants.dailyChallengeQuestions,
      );

  /// Marks today complete and grants the reward. Returns the reward granted,
  /// or 0 if today's reward was already claimed.
  int complete(int correct) {
    if (completedToday) return 0;
    final last = _store.getString('daily.lastCompleted');
    final newStreak = last == DayUtils.yesterday() ? streak + 1 : 1;
    _store.setInt('daily.streak', newStreak);
    _store.setString('daily.lastCompleted', DayUtils.today());
    _store.setInt('daily.lastScore', correct);
    _coins.earn(GameConstants.dailyChallengeReward, 'Daily Challenge completed');
    notifyListeners();
    return GameConstants.dailyChallengeReward;
  }

  void reload() => notifyListeners();
}
