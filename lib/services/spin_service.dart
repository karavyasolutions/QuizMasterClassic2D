import 'package:flutter/foundation.dart';

import '../core/constants/game_constants.dart';
import '../core/utils/date_utils.dart';
import 'coin_service.dart';
import 'storage_service.dart';

/// Spin & Win daily limit and rewards.
class SpinService extends ChangeNotifier {
  final StorageService _store;
  final CoinService _coins;

  SpinService(this._store, this._coins);

  int get spinsUsedToday => _store.getString('spin.day') == DayUtils.today()
      ? _store.getInt('spin.used')
      : 0;

  int get spinsLeft => GameConstants.spinsPerDay - spinsUsedToday;
  bool get canSpin => spinsLeft > 0;

  /// Consumes a spin and credits the reward. Returns false if none left.
  bool recordSpin(int reward) {
    if (!canSpin) return false;
    final used = spinsUsedToday + 1;
    _store.setString('spin.day', DayUtils.today());
    _store.setInt('spin.used', used);
    _coins.earn(reward, 'Spin & Win');
    notifyListeners();
    return true;
  }

  void reload() => notifyListeners();
}
