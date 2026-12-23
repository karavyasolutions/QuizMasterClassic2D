import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// "Question 3/10" with a progress bar.
class QuizProgressWidget extends StatelessWidget {
  final int current; // 1-based
  final int total;

  const QuizProgressWidget({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Question $current/$total',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: context.subtextColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: total == 0 ? 0 : current / total),
            duration: const Duration(milliseconds: 400),
            builder: (_, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 8,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

/// Circular countdown ring.
class TimerRing extends StatelessWidget {
  final int secondsLeft;
  final int totalSeconds;
  final bool frozen;

  const TimerRing({
    super.key,
    required this.secondsLeft,
    required this.totalSeconds,
    this.frozen = false,
  });

  @override
  Widget build(BuildContext context) {
    final frac = totalSeconds == 0 ? 0.0 : secondsLeft / totalSeconds;
    final color = frozen
        ? Colors.lightBlue
        : frac > 0.5
        ? AppColors.success
        : frac > 0.25
        ? AppColors.warning
        : AppColors.error;
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: frac.clamp(0, 1),
            strokeWidth: 5,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(color),
          ),
          Text(
            '$secondsLeft',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
