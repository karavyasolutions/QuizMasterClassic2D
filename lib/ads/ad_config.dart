import 'package:flutter/foundation.dart';

/// AdMob configuration for "Quiz Master Classic 2D"
/// (AdMob App ID ca-app-pub-7687233197856980~7985960208, set in
/// android/admob.properties).
///  * Debug builds always use Google's test ads.
///  * Release builds use the live IDs once all three are filled in; while
///    any is empty they keep using test ads, so nothing breaks.
/// Never tap live ads on your own phone.
class AdConfig {
  AdConfig._();

  // ---- Quiz Master Classic 2D live ad unit IDs ----
  static const _liveRewarded = 'ca-app-pub-7687233197856980/4986749002';
  static const _liveInterstitial = 'ca-app-pub-7687233197856980/4191194587';
  static const _liveBanner = 'ca-app-pub-7687233197856980/7356927322';

  // ---- Google's official test ad units ----
  static const _testRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const _testBanner = 'ca-app-pub-3940256099942544/6300978111';

  /// True when this build serves real ads.
  static bool get isLive =>
      kReleaseMode &&
      _liveRewarded.isNotEmpty &&
      _liveInterstitial.isNotEmpty &&
      _liveBanner.isNotEmpty;

  /// Rewarded video: "Watch Ad & Earn Coins" (+[rewardCoins]).
  static String get rewardedUnitId => isLive ? _liveRewarded : _testRewarded;

  /// Full-screen (interstitial) ad between games. Gives no coins.
  static String get interstitialUnitId =>
      isLive ? _liveInterstitial : _testInterstitial;

  /// Banner at the bottom of every page.
  static String get bannerUnitId => isLive ? _liveBanner : _testBanner;

  /// Hashed IDs of your own test phones: they always get test ads.
  static const testDeviceIds = <String>[
    '9A755EB38BEE6301C666E8BD719F3CF3', // Samsung Galaxy A23 (SM-A236E)
  ];

  /// Coins granted for one fully watched rewarded ad.
  static const rewardCoins = 10;

  /// Show a full-screen ad after every N finished games.
  static const interstitialEvery = 3;
}
