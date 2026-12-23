import 'package:material_ui/material_ui.dart';

import '../ads/ads.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../services/app_services.dart';
import 'coin_widget.dart';

/// Asks before any coins are taken. The player can pay with coins, watch an
/// optional rewarded video instead, or cancel.
///
/// Returns true when the action is unlocked (coins spent or video watched
/// to the end), false otherwise. Coins are only spent on "Yes".
class SpendCoinsDialog extends StatefulWidget {
  final String title;
  final IconData icon;
  final int cost;
  final String action;
  final String reason;

  const SpendCoinsDialog._({
    required this.title,
    required this.icon,
    required this.cost,
    required this.action,
    required this.reason,
  });

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required IconData icon,
    required int cost,
    required String action,
    required String reason,
  }) async {
    Ads.rewarded.retryNow();
    final r = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SpendCoinsDialog._(
        title: title,
        icon: icon,
        cost: cost,
        action: action,
        reason: reason,
      ),
    );
    return r ?? false;
  }

  @override
  State<SpendCoinsDialog> createState() => _SpendCoinsDialogState();
}

class _SpendCoinsDialogState extends State<SpendCoinsDialog> {
  bool _busy = false;
  String? _note;

  void _pay() {
    Services.settings.tap();
    if (Services.coins.spend(widget.cost, widget.reason)) {
      Navigator.pop(context, true);
    } else {
      setState(() => _note = 'Not enough coins. Watch a video instead.');
    }
  }

  Future<void> _watch() async {
    final ads = Ads.rewarded;
    if (!ads.isReady) {
      ads.retryNow();
      setState(
        () => _note =
            'No video available right now. Check your internet and try again.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _note = null;
    });
    final outcome = await ads.show(onReward: () {});
    if (!mounted) return;
    switch (outcome) {
      case AdOutcome.rewarded:
        Navigator.pop(context, true);
      case AdOutcome.closedEarly:
        setState(() {
          _busy = false;
          _note = 'Watch the whole video to use it for free.';
        });
      case AdOutcome.failed:
        setState(() {
          _busy = false;
          _note = 'The video could not be shown. Please try again.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Services.coins, Ads.rewarded]),
      builder: (context, _) {
        final balance = Services.coins.balance;
        final canPay = balance >= widget.cost;
        final adLoading = Ads.rewarded.status == AdStatus.loading;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (r) => AppColors.heroGradient.createShader(r),
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _CostBubble(icon: widget.icon, cost: widget.cost),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CoinIcon(size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Coins $balance',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: context.textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Use ${widget.cost} coins ${widget.action}?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.textColor,
                  ),
                ),
                if (_note != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _note!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                _BigButton(
                  colors: const [Color(0xFF12D27A), Color(0xFF00B862)],
                  icon: Icons.check_rounded,
                  label: canPay
                      ? 'Yes, use ${widget.cost}'
                      : 'Not enough coins',
                  onTap: canPay && !_busy ? _pay : null,
                ),
                const SizedBox(height: 12),
                _BigButton(
                  colors: const [Color(0xFFFFC21A), Color(0xFFFFA000)],
                  icon: Icons.play_circle_fill_rounded,
                  label: 'Watch video instead',
                  badge: 'AD',
                  loading: _busy || adLoading,
                  onTap: _busy ? null : _watch,
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: _busy ? null : () => Navigator.pop(context, false),
                  child: const Text(
                    'No',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CostBubble extends StatelessWidget {
  final IconData icon;
  final int cost;
  const _CostBubble({required this.icon, required this.cost});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      height: 112,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD54A), Color(0xFFFFA000)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFA000).withValues(alpha: 0.45),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 54),
          ),
          Positioned(
            right: 0,
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFF1F6B),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '-$cost',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const CoinIcon(size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  final List<Color> colors;
  final IconData icon;
  final String label;
  final String? badge;
  final bool loading;
  final VoidCallback? onTap;

  const _BigButton({
    required this.colors,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Ink(
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: colors.last.withValues(alpha: 0.4),
                  blurRadius: 0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                else
                  Icon(icon, color: Colors.white, size: 26),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
