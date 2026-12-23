import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../services/app_services.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/common.dart';
import '../../widgets/primary_button.dart';

class SpinWinScreen extends StatefulWidget {
  const SpinWinScreen({super.key});

  @override
  State<SpinWinScreen> createState() => _SpinWinScreenState();
}

class _SpinWinScreenState extends State<SpinWinScreen>
    with SingleTickerProviderStateMixin {
  static const _rewards = GameConstants.spinRewards;
  static const _colors = [
    Color(0xFFE53935),
    Color(0xFFFFB300),
    Color(0xFF43A047),
    Color(0xFF1E88E5),
    Color(0xFF8E24AA),
    Color(0xFFF4511E),
    Color(0xFF00ACC1),
    Color(0xFFD81B60),
  ];

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late Animation<double> _anim = const AlwaysStoppedAnimation(0);
  double _angle = 0;
  bool _spinning = false;
  final _rnd = Random();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    if (_spinning || !Services.spin.canSpin) return;
    Services.settings.tap();
    final index = _rnd.nextInt(_rewards.length);
    final seg = 2 * pi / _rewards.length;
    // Pointer is at the top (-pi/2). Segment i spans [i*seg, (i+1)*seg) from
    // angle -pi/2, so rotate so its centre lands under the pointer.
    final targetMod = (2 * pi - (index + 0.5) * seg) % (2 * pi);
    final current = _angle % (2 * pi);
    var delta = targetMod - current;
    if (delta < 0) delta += 2 * pi;
    final end = _angle + 6 * 2 * pi + delta;
    _anim = Tween(
      begin: _angle,
      end: end,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    setState(() => _spinning = true);
    await _c.forward(from: 0);
    _angle = end;
    final reward = _rewards[index];
    Services.spin.recordSpin(reward);
    if (!mounted) return;
    setState(() => _spinning = false);
    Services.settings.correct();
    await AppDialogs.reward(
      context,
      title: 'You won!',
      coins: reward,
      message: Services.spin.canSpin
          ? '${Services.spin.spinsLeft} spins left today.'
          : 'That was your last spin today. Come back tomorrow!',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Services.spin,
      builder: (context, _) {
        final spin = Services.spin;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Spin & Win'),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 12),
                child: CoinBalanceChip(),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Spin the wheel to win free coins!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.subtextColor,
                  ),
                ),
                const SizedBox(height: 20),
                AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _c,
                        builder: (_, _) => Transform.rotate(
                          angle: _spinning ? _anim.value : _angle,
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _WheelPainter(_rewards, _colors),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _spin,
                        child: Container(
                          width: 78,
                          height: 78,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.heroGradient,
                            border: Border.all(color: Colors.white, width: 5),
                            boxShadow: const [
                              BoxShadow(color: Colors.black38, blurRadius: 10),
                            ],
                          ),
                          child: const Text(
                            'SPIN',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ),
                      const Positioned(
                        top: -6,
                        child: Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 72,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < GameConstants.spinsPerDay; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          i < spin.spinsLeft
                              ? Icons.circle
                              : Icons.circle_outlined,
                          size: 14,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  spin.canSpin
                      ? '${spin.spinsLeft} of ${GameConstants.spinsPerDay} spins left today'
                      : 'No spins left. New spins in ${DayUtils.formatCountdown(DayUtils.untilMidnight())}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: _spinning ? 'Spinning...' : 'Spin Now',
                  icon: Icons.casino_rounded,
                  onPressed: spin.canSpin && !_spinning ? _spin : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<int> rewards;
  final List<Color> colors;
  _WheelPainter(this.rewards, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final seg = 2 * pi / rewards.length;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFB300));
    canvas.drawCircle(c, r - 6, Paint()..color = Colors.white);
    final inner = r - 12;
    for (var i = 0; i < rewards.length; i++) {
      final start = -pi / 2 + i * seg;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: inner),
        start,
        seg,
        true,
        Paint()..color = colors[i % colors.length],
      );
      // Label
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(start + seg / 2);
      final tp = TextPainter(
        text: TextSpan(
          text: '${rewards[i]}',
          style: TextStyle(
            color: Colors.white,
            fontSize: inner * 0.16,
            fontWeight: FontWeight.w900,
            fontFamily: 'Nunito',
            shadows: const [Shadow(color: Colors.black38, blurRadius: 3)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.translate(inner * 0.68, 0);
      canvas.rotate(pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
    // Rim studs.
    for (var i = 0; i < rewards.length * 2; i++) {
      final a = i * pi / rewards.length;
      canvas.drawCircle(
        c + Offset(cos(a), sin(a)) * (r - 3),
        3,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) => false;
}
