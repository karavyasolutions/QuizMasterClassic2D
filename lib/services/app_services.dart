import 'package:flutter/foundation.dart';

import 'coin_service.dart';
import 'daily_challenge_service.dart';
import 'player_service.dart';
import 'settings_service.dart';
import 'spin_service.dart';
import 'storage_service.dart';

/// Service locator for the app's singletons.
class Services {
  Services._();

  static late CoinService coins;
  static late SettingsService settings;
  static late PlayerService player;
  static late DailyChallengeService daily;
  static late SpinService spin;

  static Future<void> init() async {
    await StorageService.init();
    final store = StorageService.instance;
    coins = CoinService(store);
    settings = SettingsService(store);
    player = PlayerService(store, coins);
    daily = DailyChallengeService(store, coins);
    spin = SpinService(store, coins);
  }

  /// Everything the home screen shows, for a single ListenableBuilder.
  static Listenable get all =>
      Listenable.merge([coins, settings, player, daily, spin]);

  /// Wipes all saved data and restores defaults.
  static Future<void> resetProgress() async {
    await StorageService.instance.clearAll();
    coins.reload();
    settings.reload();
    player.reload();
    daily.reload();
    spin.reload();
  }
}
