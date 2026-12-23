import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../models/game_mode.dart';
import '../../models/question_model.dart';
import '../../repositories/category_repository.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/primary_button.dart';
import '../game_launcher.dart';

class ResultScreen extends StatelessWidget {
  final GameResult result;
  const ResultScreen({super.key, required this.result});

  String get _headline => switch (result.accuracy) {
    100 => 'Perfect Score!',
    >= 80 => 'Excellent!',
    >= 60 => 'Great Job!',
    >= 40 => 'Good Effort!',
    _ => 'Keep Practising!',
  };

  @override
  Widget build(BuildContext context) {
    final r = result;
    final canReplay = r.config.mode != GameMode.daily;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.elasticOut,
                    builder: (_, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: Icon(
                      r.accuracy >= 60
                          ? Icons.emoji_events_rounded
                          : Icons.workspace_premium_rounded,
                      size: 92,
                      color: AppColors.gold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: 500 + i * 250),
                          curve: Curves.easeOutBack,
                          builder: (_, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: Icon(
                            i < r.stars
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: i < r.stars
                                ? AppColors.gold
                                : Colors.white54,
                            size: i == 1 ? 50 : 40,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _headline,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${r.config.mode.title} · ${r.config.difficulty.label}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _Big('${r.correct}/${r.total}', 'Correct'),
                      _Big('${r.accuracy}%', 'Accuracy'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Only the Daily Challenge gives coins; normal games show no coin row.
                  if (r.coinsEarned > 0) ...[
                    Row(
                      children: [
                        const CoinIcon(size: 34),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Coins earned',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: context.textColor,
                            ),
                          ),
                        ),
                        Text(
                          '+${r.coinsEarned}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                    if (r.bonusNote != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            r.bonusNote!,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: context.subtextColor,
                            ),
                          ),
                        ),
                      ),
                    const Divider(height: 24),
                  ],
                  Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Best streak',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: context.textColor,
                          ),
                        ),
                      ),
                      Text(
                        '${r.bestStreak}',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: context.textColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (canReplay) ...[
              PrimaryButton(
                label: 'Play Again',
                icon: Icons.replay_rounded,
                onPressed: () =>
                    GameLauncher.start(context, r.config, replace: true),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton.icon(
              onPressed: () => Nav.popToHome(context),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Back to Home'),
            ),
            const SizedBox(height: 24),
            Text(
              'Review answers',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: context.textColor,
              ),
            ),
            const SizedBox(height: 10),
            if (r.answers.isEmpty)
              Text(
                'No questions were answered.',
                style: TextStyle(color: context.subtextColor),
              ),
            for (var i = 0; i < r.answers.length; i++)
              _ReviewTile(i + 1, r.answers[i]),
          ],
        ),
      ),
    );
  }
}

class _Big extends StatelessWidget {
  final String value;
  final String label;
  const _Big(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12.5),
        ),
      ],
    ),
  );
}

class _ReviewTile extends StatelessWidget {
  final int n;
  final AnswerRecord a;
  const _ReviewTile(this.n, this.a);

  @override
  Widget build(BuildContext context) {
    final q = a.question;
    final cat = CategoryRepository.instance.byId(q.categoryId);
    final c = a.correct ? AppColors.success : AppColors.error;
    final prompt = q.type == QuestionType.wordGuess
        ? 'Clue: ${q.text}'
        : q.text;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(),
        leading: CircleAvatar(
          backgroundColor: c.withValues(alpha: 0.15),
          child: Icon(
            a.correct ? Icons.check_rounded : Icons.close_rounded,
            color: c,
          ),
        ),
        title: Text(
          '$n. $prompt',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: context.textColor,
          ),
        ),
        subtitle: Text(
          cat.name,
          style: TextStyle(fontSize: 12, color: context.subtextColor),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(prompt, style: TextStyle(color: context.textColor)),
          const SizedBox(height: 6),
          Text(
            'Your answer: ${a.given ?? '— (skipped / time up)'}',
            style: TextStyle(color: c, fontWeight: FontWeight.w700),
          ),
          Text(
            'Correct answer: ${q.correctAnswer}',
            style: const TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (q.explanation.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(q.explanation, style: TextStyle(color: context.subtextColor)),
          ],
        ],
      ),
    );
  }
}
