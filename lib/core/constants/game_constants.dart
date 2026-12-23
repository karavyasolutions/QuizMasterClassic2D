/// Tunable game economy values.
class GameConstants {
  GameConstants._();

  static const startingCoins = 100;
  static const dailyLoginReward = 50;
  static const dailyLoginStreakBonus = 10; // per streak day, capped below
  static const dailyLoginStreakCap = 7;
  static const dailyChallengeReward = 200;
  static const dailyChallengeQuestions = 10;

  static const hintCost = 10;
  static const fiftyFiftyCost = 20;
  static const extraTimeCost = 15;
  static const skipCost = 10;

  /// A game counts as a win at this accuracy (percent) or higher.
  static const winAccuracy = 50;
  static const extraTimeSeconds = 15;

  static const spinsPerDay = 3;
  static const spinRewards = [10, 50, 20, 100, 25, 75, 5, 150];

  static const questionCounts = [10, 20, 30];
  static const maxCoinHistory = 200;
}
