import 'package:material_ui/material_ui.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/categories_data.dart';
import '../../models/category_model.dart';
import '../../models/game_mode.dart';
import '../../models/player_model.dart';
import '../../models/question_model.dart';
import '../../services/app_services.dart';
import '../../widgets/category_card.dart';
import '../../widgets/common.dart';

String _pct(double v) => '${(v * 100).round()}%';

/// Statistics: overall results, then win % and accuracy by game mode,
/// difficulty and category.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: ListenableBuilder(
        listenable: Services.player,
        builder: (context, _) {
          final s = Services.player.stats;
          if (s.gamesPlayed == 0 && s.battlesPlayed == 0) {
            return const EmptyState(
              icon: Icons.bar_chart_rounded,
              title: 'No games yet',
              message: 'Finish a quiz and your statistics will appear here.',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              _Overview(s),
              const SizedBox(height: 16),
              _TileGrid(s),
              const SizedBox(height: 8),
              Text(
                'A game counts as a win when you answer at least '
                '${GameConstants.winAccuracy}% of its questions correctly.',
                style: TextStyle(fontSize: 12.5, color: context.subtextColor),
              ),
              const SizedBox(height: 24),
              const SectionHeader('By game mode'),
              const SizedBox(height: 10),
              _ModeList(s),
              const SizedBox(height: 24),
              const SectionHeader('By difficulty'),
              const SizedBox(height: 10),
              _DifficultyList(s),
              const SizedBox(height: 24),
              const SectionHeader(
                'By category',
                subtitle: 'Win % and accuracy in every category',
              ),
              const SizedBox(height: 10),
              const _CategoryList(),
            ],
          );
        },
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  final PlayerStats s;
  const _Overview(this.s);

  @override
  Widget build(BuildContext context) {
    Widget big(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Row(
            children: [
              big('${s.gamesPlayed}', 'Games\ncompleted'),
              big(_pct(s.winRate), 'Win\nrate'),
              big(_pct(s.accuracy), 'Answer\naccuracy'),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: s.winRate,
              minHeight: 10,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(AppColors.gold),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${s.gamesWon} won · ${s.ratedGames - s.gamesWon} lost',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TileGrid extends StatelessWidget {
  final PlayerStats s;
  const _TileGrid(this.s);

  @override
  Widget build(BuildContext context) {
    final tiles = [
      (
        Icons.help_outline_rounded,
        '${s.questionsAnswered}',
        'Questions answered',
        AppColors.primary,
      ),
      (
        Icons.check_circle_rounded,
        '${s.correctAnswers}',
        'Correct answers',
        AppColors.success,
      ),
      (
        Icons.cancel_rounded,
        '${s.questionsAnswered - s.correctAnswers}',
        'Wrong answers',
        AppColors.error,
      ),
      (
        Icons.local_fire_department_rounded,
        '${s.bestStreak}',
        'Best streak',
        AppColors.warning,
      ),
      (
        Icons.workspace_premium_rounded,
        '${s.perfectGames}',
        'Perfect games',
        AppColors.gold,
      ),
      (
        Icons.today_rounded,
        '${s.dailyChallengesCompleted}',
        'Daily challenges',
        AppColors.primary,
      ),
      (
        Icons.abc_rounded,
        '${s.wordsGuessed}',
        'Words guessed',
        const Color(0xFF3B82F6),
      ),
      (
        Icons.people_alt_rounded,
        '${s.battlesPlayed}',
        'Battles played',
        const Color(0xFFE5484D),
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.3,
      children: [
        for (final (icon, value, label, color) in tiles)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: context.textColor,
                        ),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.subtextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Win % and accuracy bars for one group (mode / difficulty / category).
class _RateBars extends StatelessWidget {
  final double winRate;
  final double accuracy;
  const _RateBars({required this.winRate, required this.accuracy});

  @override
  Widget build(BuildContext context) {
    Widget bar(String label, double v, Color color) => Row(
      children: [
        SizedBox(
          width: 66,
          child: Text(
            label,
            style: TextStyle(fontSize: 12.5, color: context.subtextColor),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        SizedBox(
          width: 46,
          child: Text(
            _pct(v),
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: context.textColor,
            ),
          ),
        ),
      ],
    );
    return Column(
      children: [
        bar('Win', winRate, AppColors.success),
        const SizedBox(height: 6),
        bar('Accuracy', accuracy, AppColors.primary),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final GroupStats? g;
  const _GroupCard({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.g,
  });

  @override
  Widget build(BuildContext context) {
    final g = this.g;
    final played = g != null && g.games > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                        color: context.textColor,
                      ),
                    ),
                    Text(
                      played ? subtitle : 'Not played yet',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.subtextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (played) ...[
            const SizedBox(height: 10),
            _RateBars(winRate: g.winRate, accuracy: g.accuracy),
          ],
        ],
      ),
    );
  }
}

Widget _roundIcon(IconData icon, Color color) => Container(
  width: 42,
  height: 42,
  decoration: BoxDecoration(
    color: color.withValues(alpha: 0.14),
    shape: BoxShape.circle,
  ),
  child: Icon(icon, color: color, size: 22),
);

String _groupLine(GroupStats? g) => g == null
    ? ''
    : '${g.games} ${g.games == 1 ? 'game' : 'games'} · ${g.wins} won · ${g.correct}/${g.answered} correct';

class _ModeList extends StatelessWidget {
  final PlayerStats s;
  const _ModeList(this.s);

  @override
  Widget build(BuildContext context) {
    const modes = [
      (GameMode.category, 'MCQ', Color(0xFF3B82F6)),
      (GameMode.wordGuess, 'Word Guess', Color(0xFF8B3FE0)),
      (GameMode.trueFalse, 'True or False', Color(0xFF22B573)),
      (GameMode.mixed, 'Mixed Categories', Color(0xFFE5487D)),
      (GameMode.daily, 'Daily Challenge', Color(0xFFFF9F1C)),
    ];
    return Column(
      children: [
        for (final (mode, label, color) in modes)
          _GroupCard(
            leading: _roundIcon(mode.icon, color),
            title: label,
            subtitle: _groupLine(s.byMode[mode.name]),
            g: s.byMode[mode.name],
          ),
      ],
    );
  }
}

class _DifficultyList extends StatelessWidget {
  final PlayerStats s;
  const _DifficultyList(this.s);

  @override
  Widget build(BuildContext context) {
    const colors = {
      Difficulty.easy: AppColors.success,
      Difficulty.medium: AppColors.warning,
      Difficulty.hard: AppColors.error,
    };
    return Column(
      children: [
        for (final d in Difficulty.values)
          _GroupCard(
            leading: _roundIcon(Icons.speed_rounded, colors[d]!),
            title: d.label,
            subtitle: _groupLine(s.byDifficulty[d.name]),
            g: s.byDifficulty[d.name],
          ),
      ],
    );
  }
}

class _CategoryList extends StatelessWidget {
  const _CategoryList();

  @override
  Widget build(BuildContext context) {
    final player = Services.player;
    final entries =
        [for (final c in allCategories) (c, player.progressFor(c.id))]
          ..sort((a, b) {
            final byPlayed = b.$2.played.compareTo(a.$2.played);
            if (byPlayed != 0) return byPlayed;
            final byWin = b.$2.winRate.compareTo(a.$2.winRate);
            return byWin != 0 ? byWin : a.$1.name.compareTo(b.$1.name);
          });
    return Column(
      children: [for (final (c, p) in entries) _CategoryCard(c, p)],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final QuizCategory c;
  final CategoryProgress p;
  const _CategoryCard(this.c, this.p);

  @override
  Widget build(BuildContext context) {
    final played = p.played > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryIcon(c, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                        color: context.textColor,
                      ),
                    ),
                    Text(
                      played
                          ? '${p.played} ${p.played == 1 ? 'game' : 'games'} · ${p.wins} won · ${p.correct}/${p.answered} correct'
                          : 'Not played yet',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.subtextColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (played)
                Text(
                  _pct(p.winRate),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.success,
                  ),
                ),
            ],
          ),
          if (played) ...[
            const SizedBox(height: 10),
            _RateBars(winRate: p.winRate, accuracy: p.accuracy),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final d in Difficulty.values)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      p.best.containsKey(d.name)
                          ? 'Best ${d.label}: ${p.best[d.name]}%'
                          : '${d.label}: —',
                      style: TextStyle(fontSize: 12, color: context.textColor),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
