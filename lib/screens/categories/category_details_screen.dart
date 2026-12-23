import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/game_mode.dart';
import '../../models/question_model.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/question_repository.dart';
import '../../services/app_services.dart';
import '../../widgets/primary_button.dart';
import '../game_launcher.dart';
import '../select/select_widgets.dart';

class CategoryDetailsScreen extends StatefulWidget {
  final String categoryId;
  const CategoryDetailsScreen({super.key, required this.categoryId});

  @override
  State<CategoryDetailsScreen> createState() => _CategoryDetailsScreenState();
}

class _CategoryDetailsScreenState extends State<CategoryDetailsScreen> {
  Difficulty _difficulty = Difficulty.easy;
  int _count = 10;
  GameMode _mode = GameMode.category;
  bool _twoPlayers = false; // Single Player is the default
  late final _p1 = TextEditingController(text: Services.player.name);
  final _p2 = TextEditingController(text: 'Player 2');

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    super.dispose();
  }

  /// Word Guess is single-player only.
  bool get _battleAllowed => _mode != GameMode.wordGuess;

  void _start() {
    final config = GameConfig(
      mode: _mode,
      categoryIds: [widget.categoryId],
      difficulty: _difficulty,
      questionCount: _count,
    );
    if (_battleAllowed && _twoPlayers) {
      GameLauncher.startBattle(context, config, _p1.text, _p2.text);
    } else {
      GameLauncher.start(context, config);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = CategoryRepository.instance.byId(widget.categoryId);
    final repo = QuestionRepository.instance;
    return ListenableBuilder(
      listenable: Services.player,
      builder: (context, _) {
        final progress = Services.player.progressFor(cat.id);
        final available = repo.countForType(cat.id, _mode.questionType);
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 230,
                pinned: true,
                foregroundColor: Colors.white,
                backgroundColor: cat.colors.first,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    cat.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(gradient: cat.gradient),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -20,
                          bottom: -20,
                          child: Icon(
                            cat.icon,
                            size: 200,
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                        Positioned(
                          right: 24,
                          top: 80,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              cat.icon,
                              size: 44,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList.list(
                  children: [
                    Text(
                      cat.description,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.subtextColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _Stat(
                          'Questions',
                          '${repo.countFor(cat.id)}',
                          Icons.help_rounded,
                        ),
                        _Stat(
                          'Played',
                          '${progress.played}',
                          Icons.replay_rounded,
                        ),
                        _Stat(
                          'Accuracy',
                          '${(progress.accuracy * 100).round()}%',
                          Icons.track_changes_rounded,
                        ),
                        _Stat(
                          'Stars',
                          '${progress.stars}/3',
                          Icons.star_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const SelectLabel('Game type'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in const [
                          GameMode.category,
                          GameMode.trueFalse,
                          GameMode.wordGuess,
                        ])
                          ChoiceChip(
                            avatar: Icon(m.icon, size: 18),
                            label: Text(
                              m == GameMode.category ? 'Quiz (MCQ)' : m.title,
                            ),
                            selected: _mode == m,
                            onSelected: (_) => setState(() => _mode = m),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const SelectLabel('Difficulty'),
                    DifficultySelector(
                      value: _difficulty,
                      onChanged: (d) => setState(() => _difficulty = d),
                      bestScores: progress.best,
                    ),
                    const SizedBox(height: 20),
                    const SelectLabel('Number of questions'),
                    CountSelector(
                      value: _count,
                      onChanged: (c) => setState(() => _count = c),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _count > available
                          ? 'This category has $available ${_mode.title} questions; all of them will be used.'
                          : '$available ${_mode == GameMode.category ? 'quiz' : _mode.title} questions available in this category.',
                      style: TextStyle(
                        fontSize: 13,
                        color: context.subtextColor,
                      ),
                    ),
                    if (_battleAllowed) ...[
                      const SizedBox(height: 22),
                      PlayerModeSelector(
                        twoPlayers: _twoPlayers,
                        onChanged: (v) => setState(() => _twoPlayers = v),
                        player1: _p1,
                        player2: _p2,
                      ),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: _battleAllowed && _twoPlayers
                          ? 'Start Battle'
                          : 'Start Quiz',
                      icon: _battleAllowed && _twoPlayers
                          ? Icons.sports_kabaddi_rounded
                          : Icons.play_arrow_rounded,
                      gradient: _battleAllowed && _twoPlayers
                          ? AppColors.battleGradient
                          : cat.gradient,
                      onPressed: available == 0 ? null : _start,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppColors.subtext,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _battleAllowed && _twoPlayers
                              ? 'Pass the phone: same questions, turn by turn'
                              : 'Answer faster for a higher score',
                          style: TextStyle(
                            color: context.subtextColor,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _Stat(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: context.textColor,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: context.subtextColor),
            ),
          ],
        ),
      ),
    );
  }
}
