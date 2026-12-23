import 'package:material_ui/material_ui.dart';

import '../../widgets/coin_widget.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/question_model.dart';
import '../../repositories/category_repository.dart';
import '../../widgets/category_card.dart';

enum OptionState { idle, correct, wrong, dimmed, hidden }

class OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final OptionState state;
  final VoidCallback? onTap;

  const OptionTile({
    super.key,
    required this.label,
    required this.text,
    required this.state,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (state == OptionState.hidden) {
      return const SizedBox(height: 62);
    }
    final (Color border, Color bg, IconData? icon) = switch (state) {
      OptionState.correct => (
        AppColors.success,
        AppColors.success.withValues(alpha: 0.12),
        Icons.check_circle_rounded,
      ),
      OptionState.wrong => (
        AppColors.error,
        AppColors.error.withValues(alpha: 0.12),
        Icons.cancel_rounded,
      ),
      OptionState.dimmed => (
        Colors.grey.withValues(alpha: 0.3),
        context.cardColor,
        null,
      ),
      _ => (AppColors.primary.withValues(alpha: 0.25), context.cardColor, null),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 2),
        boxShadow: [
          if (state == OptionState.idle)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: state == OptionState.idle
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : border.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: state == OptionState.idle
                          ? AppColors.primary
                          : border,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: state == OptionState.dimmed
                          ? context.subtextColor
                          : context.textColor,
                    ),
                  ),
                ),
                if (icon != null) Icon(icon, color: border),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Card with category chip + question text.
class QuestionCard extends StatelessWidget {
  final Question question;
  final String? label;
  const QuestionCard({super.key, required this.question, this.label});

  @override
  Widget build(BuildContext context) {
    final cat = CategoryRepository.instance.byId(question.categoryId);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryIcon(cat, size: 28),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cat.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: context.subtextColor,
                  ),
                ),
              ),
              DifficultyPill(question.difficulty),
            ],
          ),
          if (label != null) ...[
            const SizedBox(height: 12),
            Text(
              label!,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            question.text,
            style: TextStyle(
              fontSize: 20,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: context.textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class DifficultyPill extends StatelessWidget {
  final Difficulty d;
  const DifficultyPill(this.d, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = switch (d) {
      Difficulty.easy => AppColors.success,
      Difficulty.medium => AppColors.warning,
      Difficulty.hard => AppColors.error,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        d.label,
        style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}

/// Feedback panel shown after answering.
class FeedbackPanel extends StatelessWidget {
  final bool correct;
  final bool timedOut;
  final String correctAnswer;
  final String explanation;
  final int points;
  final String nextLabel;
  final VoidCallback onNext;

  const FeedbackPanel({
    super.key,
    required this.correct,
    required this.correctAnswer,
    required this.explanation,
    required this.onNext,
    required this.nextLabel,
    this.timedOut = false,
    this.points = 0,
  });

  @override
  Widget build(BuildContext context) {
    final c = correct ? AppColors.success : AppColors.error;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.translate(
        offset: Offset(0, 40 * (1 - v)),
        child: Opacity(opacity: v.clamp(0, 1), child: child),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct ? Icons.celebration_rounded : Icons.info_rounded,
                  color: c,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    correct
                        ? 'Correct!'
                        : timedOut
                        ? 'Time\'s up!  Answer: $correctAnswer'
                        : 'Incorrect.  Answer: $correctAnswer',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: c,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            if (explanation.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                explanation,
                style: TextStyle(color: context.textColor, height: 1.35),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: onNext, child: Text(nextLabel)),
            ),
          ],
        ),
      ),
    );
  }
}

class LifelineButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int cost;
  final bool used;
  final VoidCallback? onTap;

  const LifelineButton({
    super.key,
    required this.icon,
    required this.label,
    required this.cost,
    required this.used,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Opacity(
        opacity: used || onTap == null ? 0.4 : 1,
        child: Material(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: used ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  Icon(icon, color: AppColors.primary, size: 22),
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: context.textColor,
                    ),
                  ),
                  used
                      ? const Text(
                          'Used',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.gold,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CoinIcon(size: 13),
                            const SizedBox(width: 3),
                            Text(
                              '$cost',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.gold,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
