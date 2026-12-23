import 'package:material_ui/material_ui.dart';

import '../../ads/ad_config.dart';
import '../../ads/ads.dart';
import '../../core/theme/app_colors.dart';
import '../../services/app_services.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/common.dart';

/// "Watch Ad & Earn Coins": a rewarded video grants +10 coins, only when
/// the ad network confirms it was watched to the end.
class WatchAdCard extends StatefulWidget {
  const WatchAdCard({super.key});

  @override
  State<WatchAdCard> createState() => _WatchAdCardState();
}

class _WatchAdCardState extends State<WatchAdCard> {
  bool _busy = false;

  Future<void> _watch() async {
    final ads = Ads.rewarded;
    if (!ads.isReady) {
      ads.retryNow();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              'No ad available right now. Check your internet and try again.',
            ),
          ),
        );
      return;
    }
    setState(() => _busy = true);
    final outcome = await ads.show(
      onReward: () {
        Services.coins.earn(AdConfig.rewardCoins, 'Watched ad');
      },
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case AdOutcome.rewarded:
        await AppDialogs.reward(
          context,
          title: 'Thanks for watching!',
          coins: AdConfig.rewardCoins,
        );
      case AdOutcome.closedEarly:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Watch the whole video to earn coins.'),
          ),
        );
      case AdOutcome.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('The ad could not be shown. Please try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Ads.rewarded,
      builder: (context, _) {
        final status = Ads.rewarded.status;
        final loading = status == AdStatus.loading || _busy;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFB020), Color(0xFFFF7A00)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'AD · Optional video',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Watch Ad & Earn Coins',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const CoinIcon(size: 18),
                        const SizedBox(width: 6),
                        Text(
                          '+${AdConfig.rewardCoins} coins per video',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFE36A00),
                  minimumSize: const Size(84, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: _busy ? null : _watch,
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Color(0xFFE36A00),
                        ),
                      )
                    : const Text('Watch'),
              ),
            ],
          ),
        );
      },
    );
  }
}
