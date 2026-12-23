import 'package:material_ui/material_ui.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/question_model.dart';

class SelectLabel extends StatelessWidget {
  final String text;
  const SelectLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: context.textColor,
      ),
    ),
  );
}

class DifficultySelector extends StatelessWidget {
  final Difficulty value;
  final ValueChanged<Difficulty> onChanged;
  final Map<String, int>? bestScores;

  const DifficultySelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.bestScores,
  });

  static const _colors = {
    Difficulty.easy: AppColors.success,
    Difficulty.medium: AppColors.warning,
    Difficulty.hard: AppColors.error,
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final d in Difficulty.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => onChanged(d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: value == d ? _colors[d] : context.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _colors[d]!, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        d.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: value == d ? Colors.white : _colors[d],
                        ),
                      ),
                      if (bestScores != null)
                        Text(
                          bestScores![d.name] == null
                              ? 'Not played'
                              : 'Best ${bestScores![d.name]}%',
                          style: TextStyle(
                            fontSize: 11,
                            color: value == d
                                ? Colors.white
                                : context.subtextColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class CountSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final List<int> options;
  const CountSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.options = GameConstants.questionCounts,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final c in options)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => onChanged(c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: value == c ? AppColors.heroGradient : null,
                    color: value == c ? null : context.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    '$c Qs',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: value == c ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Battle Mode" chooser shown above the Start button:
/// Single Player (default) or Two Players with name fields.
class PlayerModeSelector extends StatelessWidget {
  final bool twoPlayers;
  final ValueChanged<bool> onChanged;
  final TextEditingController player1;
  final TextEditingController player2;
  final bool showLabel;

  const PlayerModeSelector({
    super.key,
    required this.twoPlayers,
    required this.onChanged,
    required this.player1,
    required this.player2,
    this.showLabel = true,
  });

  Widget _option(
    BuildContext context,
    bool value,
    IconData icon,
    String label,
  ) {
    final selected = twoPlayers == value;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: GestureDetector(
          onTap: () => onChanged(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              gradient: selected
                  ? (value ? AppColors.battleGradient : AppColors.heroGradient)
                  : null,
              color: selected ? null : context.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (value ? AppColors.error : AppColors.primary).withValues(
                  alpha: selected ? 0 : 0.5,
                ),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected
                      ? Colors.white
                      : (value ? AppColors.error : AppColors.primary),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: selected
                          ? Colors.white
                          : (value ? AppColors.error : AppColors.primary),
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

  Widget _name(BuildContext context, TextEditingController c, String hint) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: TextField(
            controller: c,
            maxLength: 14,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800),
            decoration: InputDecoration(
              counterText: '',
              isDense: true,
              hintText: hint,
              prefixIcon: const Icon(Icons.person_rounded, size: 20),
              filled: true,
              fillColor: context.cardColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.error.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) const SelectLabel('Battle Mode'),
        Row(
          children: [
            _option(context, false, Icons.person_rounded, 'Single Player'),
            _option(context, true, Icons.people_alt_rounded, 'Two Players'),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          child: twoPlayers
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      _name(context, player1, 'Player 1'),
                      _name(context, player2, 'Player 2'),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
