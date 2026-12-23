import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

enum AdStatus { loading, ready, showing, unavailable }

enum AdOutcome { rewarded, closedEarly, failed }

Future<void>? _init;

/// Initialises AdMob once, after asking for consent where the law needs it
/// (EEA/UK, via Google's UMP consent form). Safe to call many times.
Future<void> initMobileAds() => _init ??= _doInit();

Future<void> _doInit() async {
  await _requestConsent();
  await MobileAds.instance.updateRequestConfiguration(
    // Google Play Families policy: treat every request as child-directed,
    // under the age of consent, and limit ads to the G (all ages) rating.
    RequestConfiguration(
      maxAdContentRating: MaxAdContentRating.g,
      ageRestrictedTreatment: AgeRestrictedTreatment.child,
      testDeviceIds: AdConfig.testDeviceIds,
    ),
  );
  await MobileAds.instance.initialize();
}

Future<void> _requestConsent() {
  final done = Completer<void>();
  void finish() {
    if (!done.isCompleted) done.complete();
  }

  try {
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(tagForUnderAgeOfConsent: true),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => finish()),
      (_) => finish(),
    );
  } catch (_) {
    finish();
  }
  return done.future.timeout(const Duration(seconds: 15), onTimeout: () {});
}

/// Global ad objects.
class Ads {
  Ads._();
  static final rewarded = RewardedAds();
  static final interstitial = InterstitialAds();
  static int _gamesSinceInterstitial = 0;
  static DateTime? _lastFullScreen;

  /// Records that a full-screen ad was just closed.
  static void markFullScreenShown() => _lastFullScreen = DateTime.now();

  /// Starts loading ads in the background. Never blocks gameplay.
  static void start() {
    unawaited(rewarded.start());
    unawaited(interstitial.start());
  }

  /// Call when a game finishes; shows a full-screen ad every
  /// [AdConfig.interstitialEvery] games. Returns when it is closed.
  static Future<void> onGameFinished() async {
    _gamesSinceInterstitial++;
    if (_gamesSinceInterstitial < AdConfig.interstitialEvery) return;
    // Never stack full-screen ads: skip if one was shown in the last 2 min.
    final last = _lastFullScreen;
    if (last != null && DateTime.now().difference(last).inSeconds < 120) return;
    if (await interstitial.show()) {
      _gamesSinceInterstitial = 0;
      markFullScreenShown();
    }
  }
}

/// Keeps one rewarded ad preloaded, retries with back-off when offline, and
/// runs the reward callback at most once per ad.
class RewardedAds extends ChangeNotifier {
  RewardedAd? _ad;
  AdStatus status = AdStatus.loading;
  Timer? _retry;
  int _failures = 0;
  bool _started = false;

  bool get isReady => status == AdStatus.ready;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await initMobileAds();
    } catch (_) {}
    await _load();
  }

  void _set(AdStatus s) {
    status = s;
    notifyListeners();
  }

  Future<void> _load() async {
    _retry?.cancel();
    _set(AdStatus.loading);
    final done = Completer<bool>();
    try {
      await RewardedAd.load(
        adUnitId: AdConfig.rewardedUnitId,
        request: const AdRequest(nonPersonalizedAds: true),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _ad?.dispose();
            _ad = ad;
            if (!done.isCompleted) done.complete(true);
          },
          onAdFailedToLoad: (_) {
            if (!done.isCompleted) done.complete(false);
          },
        ),
      );
    } catch (_) {
      if (!done.isCompleted) done.complete(false);
    }
    final ok = await done.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () => false,
    );
    if (status == AdStatus.showing) return;
    if (ok) {
      _failures = 0;
      _set(AdStatus.ready);
    } else {
      _set(AdStatus.unavailable);
      final wait = const [10, 30, 60, 120][_failures.clamp(0, 3)];
      _failures++;
      _retry = Timer(Duration(seconds: wait), _load);
    }
  }

  /// Retry immediately (e.g. when the player taps the button).
  void retryNow() {
    if (_started && status == AdStatus.unavailable) _load();
  }

  /// Shows the ad; [onReward] runs once, only if the SDK confirms the
  /// video was watched to the end.
  Future<AdOutcome> show({required void Function() onReward}) async {
    final ad = _ad;
    if (status != AdStatus.ready || ad == null) return AdOutcome.failed;
    _ad = null;
    _set(AdStatus.showing);
    var earned = false;
    final closed = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        // Give a late reward event a moment to arrive.
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!closed.isCompleted) closed.complete(true);
        });
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) closed.complete(false);
      },
    );
    try {
      await ad.show(
        onUserEarnedReward: (_, _) {
          if (earned) return;
          earned = true;
          onReward();
        },
      );
    } catch (_) {
      ad.dispose();
      if (!closed.isCompleted) closed.complete(false);
    }
    final shown = await closed.future;
    if (shown) Ads.markFullScreenShown();
    status = AdStatus.loading;
    unawaited(_load()); // preload the next one
    if (earned) return AdOutcome.rewarded;
    return shown ? AdOutcome.closedEarly : AdOutcome.failed;
  }
}

/// Keeps one full-screen ad preloaded. It never grants coins.
class InterstitialAds {
  InterstitialAd? _ad;
  bool _loading = false, _started = false;
  Timer? _retry;
  int _failures = 0;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await initMobileAds();
    } catch (_) {}
    await _load();
  }

  Future<void> _load() async {
    if (_loading || _ad != null) return;
    _loading = true;
    _retry?.cancel();
    final done = Completer<bool>();
    try {
      await InterstitialAd.load(
        adUnitId: AdConfig.interstitialUnitId,
        request: const AdRequest(nonPersonalizedAds: true),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _ad = ad;
            if (!done.isCompleted) done.complete(true);
          },
          onAdFailedToLoad: (_) {
            if (!done.isCompleted) done.complete(false);
          },
        ),
      );
    } catch (_) {
      if (!done.isCompleted) done.complete(false);
    }
    final ok = await done.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () => false,
    );
    _loading = false;
    if (!ok) {
      final wait = const [15, 30, 60, 120][_failures.clamp(0, 3)];
      _failures++;
      _retry = Timer(Duration(seconds: wait), _load);
    } else {
      _failures = 0;
    }
  }

  /// Shows the ad if ready; completes when it is closed.
  Future<bool> show() async {
    final ad = _ad;
    if (ad == null) {
      unawaited(_load());
      return false;
    }
    _ad = null;
    final closed = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!closed.isCompleted) closed.complete(true);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) closed.complete(false);
      },
    );
    try {
      await ad.show();
    } catch (_) {
      ad.dispose();
      if (!closed.isCompleted) closed.complete(false);
    }
    final shown = await closed.future;
    unawaited(_load());
    return shown;
  }
}
