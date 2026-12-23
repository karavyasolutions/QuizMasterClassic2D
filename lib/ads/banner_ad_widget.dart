import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'ad_config.dart';
import 'ads.dart';

/// A standard 320x50 banner. Takes no space until an ad has loaded, so with
/// no internet the screen looks exactly as before.
class BannerAdBox extends StatefulWidget {
  const BannerAdBox({super.key});

  @override
  State<BannerAdBox> createState() => _BannerAdBoxState();
}

class _BannerAdBoxState extends State<BannerAdBox> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await initMobileAds();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final ad = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: AdSize.banner,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    // Clearly labelled and visually separated from the app's own buttons
    // (Google Play Families ad format requirements).
    final dark = context.isDark;
    return Semantics(
      label: 'Advertisement',
      container: true,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1B1726) : const Color(0xFFEDECF2),
          border: Border(
            top: BorderSide(color: dark ? Colors.white24 : Colors.black12),
            bottom: BorderSide(color: dark ? Colors.white24 : Colors.black12),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: dark
                    ? Colors.white12
                    : Colors.black.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Advertisement',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: dark ? Colors.white60 : Colors.black54,
                ),
              ),
            ),
            SizedBox(
              width: ad.size.width.toDouble(),
              height: ad.size.height.toDouble(),
              child: AdWidget(ad: ad),
            ),
          ],
        ),
      ),
    );
  }
}

/// Puts one banner under EVERY page of the app (wraps the Navigator via
/// MaterialApp.builder), so no screen is left without it. Hidden on the
/// splash screen and while the keyboard is open.
class AppBannerFrame extends StatelessWidget {
  final Widget child;
  const AppBannerFrame({super.key, required this.child});

  /// Turned on once the splash screen is done.
  static final visible = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return ValueListenableBuilder<bool>(
      valueListenable: visible,
      builder: (context, show, _) {
        final bannerOn = show && !keyboard;
        return Column(
          children: [
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: bannerOn,
                child: child,
              ),
            ),
            if (show)
              Offstage(
                offstage: keyboard,
                child: Material(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: const SafeArea(top: false, child: BannerAdBox()),
                ),
              ),
          ],
        );
      },
    );
  }
}
