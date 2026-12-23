import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/nav.dart';
import '../../models/game_mode.dart';
import '../../services/app_services.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/common.dart';
import '../daily_challenge/daily_challenge_screen.dart';
import '../profile/profile_screen.dart';
import '../select/select_category_screen.dart';
import '../settings/coin_history_screen.dart';
import '../settings/settings_screen.dart';
import '../statistics/statistics_screen.dart';
import 'home_widgets.dart';
import 'watch_ad_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Services.all,
        builder: (context, _) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverList.list(
                children: [
                  const _TopBar(),
                  const SizedBox(height: 14),
                  _Header(),
                  const SizedBox(height: 20),
                  const _DailyChallengeCard(),
                  const SizedBox(height: 28),
                  const SectionHeader('Quick Play'),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 172,
                    child: Row(
                      children: [
                        Expanded(
                          child: QuickPlayCard(
                            title: 'MCQ',
                            subtitle: 'Pick a category',
                            tint: AppColors.mcqTint,
                            art: const McqArt(),
                            onTap: () => Nav.push(
                              context,
                              const SelectCategoryScreen(
                                mode: GameMode.category,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: QuickPlayCard(
                            title: 'Word Guess',
                            subtitle: 'Guess the word',
                            tint: AppColors.wordGuessTint,
                            art: const WordBlocksArt(),
                            onTap: () => Nav.push(
                              context,
                              const SelectCategoryScreen(
                                mode: GameMode.wordGuess,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: QuickPlayCard(
                            title: 'True or False',
                            subtitle: 'Fact or fiction?',
                            tint: AppColors.trueFalseTint,
                            art: const TrueFalseArt(),
                            onTap: () => Nav.push(
                              context,
                              const SelectCategoryScreen(
                                mode: GameMode.trueFalse,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(
                    'Free Coins',
                    subtitle: 'Watch a short video to earn coins',
                  ),
                  const SizedBox(height: 14),
                  const WatchAdCard(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// App name with the Statistics and Settings buttons.
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Quiz Master',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
            color: context.isDark ? AppColors.primaryLight : AppColors.primary,
          ),
        ),
        const Spacer(),
        _HeaderIconButton(
          icon: Icons.bar_chart_rounded,
          tooltip: 'Statistics',
          onTap: () => Nav.push(context, const StatisticsScreen()),
        ),
        const SizedBox(width: 10),
        _HeaderIconButton(
          icon: Icons.settings_rounded,
          tooltip: 'Settings',
          onTap: () => Nav.push(context, const SettingsScreen()),
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.primary.withValues(alpha: 0.12),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            Services.settings.tap();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(
              icon,
              size: 24,
              color: context.isDark
                  ? AppColors.primaryLight
                  : AppColors.primary,
              semanticLabel: tooltip,
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final player = Services.player;
    return Row(
      children: [
        GestureDetector(
          onTap: () => Nav.push(context, const ProfileScreen()),
          child: Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: Text(player.avatar, style: const TextStyle(fontSize: 26)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, ${player.name} 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: context.textColor,
                ),
              ),
              Text(
                'Ready for your next challenge?',
                style: TextStyle(fontSize: 14, color: context.subtextColor),
              ),
            ],
          ),
        ),
        CoinBalanceChip(
          onTap: () => Nav.push(context, const CoinHistoryScreen()),
        ),
      ],
    );
  }
}

class _DailyChallengeCard extends StatefulWidget {
  const _DailyChallengeCard();

  @override
  State<_DailyChallengeCard> createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends State<_DailyChallengeCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (Services.daily.completedToday && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = Services.daily.completedToday;
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
              child: Icon(
                Icons.track_changes_rounded,
                size: 90,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    Services.daily.streak > 0
                        ? '🔥  DAILY CHALLENGE  ·  ${Services.daily.streak} day streak'
                        : '🔥  DAILY CHALLENGE',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Test Your Knowledge',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  done
                      ? 'Completed! Next challenge in ${DayUtils.formatCountdown(DayUtils.untilMidnight())}'
                      : '${GameConstants.dailyChallengeQuestions} fresh questions. Earn extra coins every day.',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CoinBadge(
                      done
                          ? 'Claimed'
                          : '+${GameConstants.dailyChallengeReward} Coin',
                    ),
                    const Spacer(),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(0, 46),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      onPressed: () =>
                          Nav.push(context, const DailyChallengeScreen()),
                      child: Text(done ? 'View Result' : 'Start Challenge'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
