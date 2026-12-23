import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/nav.dart';
import '../../models/game_mode.dart';
import '../../models/question_model.dart';
import '../../repositories/category_repository.dart';
import '../../services/app_services.dart';
import '../../widgets/category_card.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/primary_button.dart';
import '../quiz/quiz_screen.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  Timer? _timer;
  late final List<Question> _questions = Services.daily.todaysQuestions();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    Nav.replace(
      context,
      QuizScreen(
        config: GameConfig(
          mode: GameMode.daily,
          categoryIds: {for (final q in _questions) q.categoryId}.toList(),
          difficulty: Difficulty.medium,
          questionCount: _questions.length,
        ),
        questions: _questions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daily = Services.daily;
    final done = daily.completedToday;
    final cats = {for (final q in _questions) q.categoryId}
        .map(CategoryRepository.instance.byId)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Challenge'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: CoinBalanceChip(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Icon(
                  done
                      ? Icons.verified_rounded
                      : Icons.local_fire_department_rounded,
                  color: Colors.white,
                  size: 64,
                ),
                const SizedBox(height: 8),
                Text(
                  done ? 'Challenge Complete!' : 'Today\'s Challenge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  done
                      ? 'You scored ${daily.lastScore}/${GameConstants.dailyChallengeQuestions} today.'
                      : '${_questions.length} questions from ${cats.length} categories. Finish them all to claim your reward.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 14.5),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    CoinBadge(
                      done
                          ? 'Reward claimed'
                          : '+${GameConstants.dailyChallengeReward} Coins',
                    ),
                    if (daily.streak > 0)
                      CoinBadge(
                        '🔥 ${daily.streak} day streak',
                        showCoin: false,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.timer_outlined,
                  color: AppColors.primary,
                  size: 30,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    done ? 'Next challenge in' : 'Time left today',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: context.textColor,
                    ),
                  ),
                ),
                Text(
                  DayUtils.formatCountdown(DayUtils.untilMidnight()),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    color: AppColors.primary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Today\'s topics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in cats)
                Chip(avatar: CategoryIcon(c, size: 24), label: Text(c.name)),
            ],
          ),
          const SizedBox(height: 24),
          if (!done)
            PrimaryButton(
              label: 'Start Challenge',
              icon: Icons.play_arrow_rounded,
              onPressed: _questions.isEmpty ? null : _start,
            )
          else
            Text(
              'Come back tomorrow for 10 new questions. Keep your streak alive!',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.subtextColor),
            ),
        ],
      ),
    );
  }
}
