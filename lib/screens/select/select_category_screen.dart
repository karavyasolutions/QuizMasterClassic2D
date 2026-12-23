import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/game_mode.dart';
import '../../models/question_model.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/question_repository.dart';
import '../../services/app_services.dart';
import '../../services/storage_service.dart';
import '../../widgets/category_card.dart';
import '../../widgets/common.dart';
import '../../widgets/primary_button.dart';
import '../game_launcher.dart';
import 'select_widgets.dart';

/// Shared category picker for MCQ, Word Guess, True or False and Mixed
/// Categories.
/// All categories come from the same [CategoryRepository].
class SelectCategoryScreen extends StatefulWidget {
  final GameMode mode;
  final String? title;
  const SelectCategoryScreen({super.key, required this.mode, this.title});

  @override
  State<SelectCategoryScreen> createState() => _SelectCategoryScreenState();
}

class _SelectCategoryScreenState extends State<SelectCategoryScreen> {
  final _repo = CategoryRepository.instance;
  late Set<String> _selected;
  late Difficulty _difficulty;
  late int _count;
  bool _twoPlayers = false; // Single Player is the default
  late final _p1 = TextEditingController(text: Services.player.name);
  final _p2 = TextEditingController(text: 'Player 2');

  bool get _battleAllowed => widget.mode != GameMode.wordGuess;

  String get _modeName =>
      widget.mode == GameMode.category ? 'MCQ' : widget.mode.title;

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    super.dispose();
  }

  String get _prefix => 'select.${widget.mode.name}';

  @override
  void initState() {
    super.initState();
    final store = StorageService.instance;
    final saved = store.getJson('$_prefix.cats');
    _selected = saved is List
        ? saved.cast<String>().where(_repo.allIds.contains).toSet()
        : (widget.mode == GameMode.mixed ? _repo.allIds.toSet() : <String>{});
    _difficulty =
        Difficulty.values[store
            .getInt('$_prefix.diff')
            .clamp(0, Difficulty.values.length - 1)];
    final c = store.getInt('$_prefix.count', 10);
    _count = const [10, 20, 30].contains(c) ? c : 10;
  }

  void _save() {
    final store = StorageService.instance;
    store.setJson('$_prefix.cats', _selected.toList());
    store.setInt('$_prefix.diff', _difficulty.index);
    store.setInt('$_prefix.count', _count);
  }

  /// MCQ, Word Guess and True or False offer 'Mixed Categories' as the last tile.
  bool get _showMixedTile => widget.mode != GameMode.mixed;

  bool get _allSelected => _selected.length == _repo.all.length;

  int get _available => _selected.fold(
    0,
    (a, id) =>
        a +
        QuestionRepository.instance.countForType(id, widget.mode.questionType),
  );

  void _start() {
    Services.settings.tap();
    _save();
    final config = GameConfig(
      mode: widget.mode,
      categoryIds: _selected.toList(),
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
    final cats = _repo.all;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title ?? 'Select Category'),
            Text(
              _modeName,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text(
                  '${_selected.length} of ${cats.length} selected',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: context.subtextColor,
                  ),
                ),
                const Spacer(),
                FilterChip(
                  label: const Text('Select All'),
                  selected: _allSelected,
                  onSelected: (v) => setState(() {
                    _selected = v ? _repo.allIds.toSet() : <String>{};
                  }),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisExtent: 124,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: cats.length + (_showMixedTile ? 1 : 0),
              itemBuilder: (context, index) {
                if (_showMixedTile && index == cats.length) {
                  return MixedCategoriesTile(
                    selected: _allSelected,
                    onTap: () => setState(() {
                      Services.settings.tap();
                      _selected = _allSelected
                          ? <String>{}
                          : _repo.allIds.toSet();
                    }),
                  );
                }
                final c = cats[index];
                final on = _selected.contains(c.id);
                final n = QuestionRepository.instance.countForType(
                  c.id,
                  widget.mode.questionType,
                );
                return GestureDetector(
                  onTap: () => setState(() {
                    Services.settings.tap();
                    on ? _selected.remove(c.id) : _selected.add(c.id);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: on
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : context.cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: on ? AppColors.primary : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CategoryIcon(c, size: 46),
                              const SizedBox(height: 8),
                              FitWordsText(
                                c.name,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  height: 1.1,
                                  color: context.textColor,
                                ),
                              ),
                              Text(
                                '$n Qs',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: context.subtextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Icon(
                            on
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: on
                                ? AppColors.primary
                                : Colors.grey.shade400,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DifficultySelector(
                    value: _difficulty,
                    onChanged: (d) => setState(() => _difficulty = d),
                  ),
                  const SizedBox(height: 10),
                  CountSelector(
                    value: _count,
                    onChanged: (c) => setState(() => _count = c),
                  ),
                  if (_battleAllowed) ...[
                    const SizedBox(height: 10),
                    PlayerModeSelector(
                      showLabel: false,
                      twoPlayers: _twoPlayers,
                      onChanged: (v) => setState(() => _twoPlayers = v),
                      player1: _p1,
                      player2: _p2,
                    ),
                  ],
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: _selected.isEmpty
                        ? 'Select at least one category'
                        : _battleAllowed && _twoPlayers
                        ? 'Start Battle'
                        : 'Start $_modeName',
                    gradient: _battleAllowed && _twoPlayers
                        ? AppColors.battleGradient
                        : AppColors.heroGradient,
                    icon: _selected.isEmpty ? null : Icons.play_arrow_rounded,
                    onPressed: _selected.isEmpty ? null : _start,
                  ),
                  if (_selected.isNotEmpty && _available < _count)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Only $_available questions available. Select more categories for a longer game.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.subtextColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
