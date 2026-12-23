import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../services/app_services.dart';

/// The game's coin icon: a gold money bag with a dollar sign, the same
/// icon as the Jigsaw game. Used everywhere coins are shown.
class CoinIcon extends StatelessWidget {
  final double size;
  const CoinIcon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: MoneyBagPainter()),
    );
  }
}

/// Draws a tied gold money bag with a "\$" on it, filling a square box.
class MoneyBagPainter extends CustomPainter {
  const MoneyBagPainter();

  static const _dark = Color(0xFF9A5A00);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.05
      ..strokeJoin = StrokeJoin.round
      ..color = _dark;

    // Bag body.
    final body = Path()
      ..moveTo(0.37 * w, 0.36 * h)
      ..cubicTo(0.08 * w, 0.50 * h, 0.02 * w, 0.82 * h, 0.22 * w, 0.94 * h)
      ..quadraticBezierTo(0.5 * w, 1.0 * h, 0.78 * w, 0.94 * h)
      ..cubicTo(0.98 * w, 0.82 * h, 0.92 * w, 0.50 * h, 0.63 * w, 0.36 * h)
      ..close();
    final fill = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.2),
        radius: 0.9,
        colors: [Color(0xFFFFF2A8), Color(0xFFFFC83A), Color(0xFFE08E00)],
        stops: [0, 0.5, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(body, fill);
    canvas.drawPath(body, outline);

    // Gathered top above the tie.
    final top = Path()
      ..moveTo(0.40 * w, 0.33 * h)
      ..quadraticBezierTo(0.18 * w, 0.14 * h, 0.28 * w, 0.05 * h)
      ..quadraticBezierTo(0.40 * w, 0.13 * h, 0.50 * w, 0.04 * h)
      ..quadraticBezierTo(0.60 * w, 0.13 * h, 0.72 * w, 0.05 * h)
      ..quadraticBezierTo(0.82 * w, 0.14 * h, 0.60 * w, 0.33 * h)
      ..close();
    canvas.drawPath(top, fill);
    canvas.drawPath(top, outline);

    // Rope tie.
    final tie = RRect.fromRectAndRadius(
      Rect.fromLTRB(0.31 * w, 0.29 * h, 0.69 * w, 0.40 * h),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(tie, Paint()..color = const Color(0xFFC0392B));
    canvas.drawRRect(tie, outline..strokeWidth = w * 0.035);

    // Dollar sign.
    final tp = TextPainter(
      text: TextSpan(
        text: r'$',
        style: TextStyle(
          color: _dark,
          fontSize: h * 0.44,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((w - tp.width) / 2, 0.70 * h - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant MoneyBagPainter oldDelegate) => false;
}

/// Live coin balance pill; tapping opens coin history.
class CoinBalanceChip extends StatelessWidget {
  final VoidCallback? onTap;
  final bool onDark;
  const CoinBalanceChip({super.key, this.onTap, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Services.coins,
      builder: (context, _) => Material(
        color: onDark
            ? Colors.white.withValues(alpha: 0.18)
            : AppColors.primary.withValues(alpha: 0.12),
        shape: StadiumBorder(
          side: BorderSide(
            color: onDark
                ? Colors.white54
                : AppColors.primary.withValues(alpha: 0.6),
            width: 1.5,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CoinIcon(size: 22),
                const SizedBox(width: 8),
                TweenAnimationBuilder<int>(
                  tween: IntTween(end: Services.coins.balance),
                  duration: const Duration(milliseconds: 600),
                  builder: (_, v, _) => Text(
                    '$v',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: onDark ? Colors.white : AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "+200 Coin" style badge.
class CoinBadge extends StatelessWidget {
  final String label;
  final bool showCoin;
  const CoinBadge(this.label, {super.key, this.showCoin = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showCoin) ...[const CoinIcon(size: 20), const SizedBox(width: 8)],
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
