import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/game_mode.dart';
import '../../models/question_model.dart';
import '../../services/app_services.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/spend_coins_dialog.dart';
import '../../widgets/common.dart';
import '../../widgets/quiz_progress_widget.dart';
import '../game_session.dart';
import '../quiz/quiz_widgets.dart';

/// Word Guess: fill in the missing letters of a word from a clue.
class WordGuessScreen extends StatefulWidget {
  final GameConfig config;
  final List<Question> questions;
  const WordGuessScreen({
    super.key,
    required this.config,
    required this.questions,
  });

  @override
  State<WordGuessScreen> createState() => _WordGuessScreenState();
}

class _Tile {
  final int id;
  final String letter;
  bool used = false;
  _Tile(this.id, this.letter);
}

class _WordGuessScreenState extends State<WordGuessScreen> {
  late final GameSession _s = GameSession(widget.config, widget.questions);
  final _rnd = Random();

  late String _word;
  late List<bool> _revealed; // letters given by the puzzle or by hints
  late List<int?> _filled; // tile id placed in each blank position
  late List<_Tile> _tiles;
  bool _answered = false;
  bool _showHint = false;
  int _points = 0;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  void _setup() {
    _word = _s.current.correctAnswer.toUpperCase();
    final n = _word.length;
    // Reveal about a third of the letters (fewer on hard).
    final revealCount = switch (_s.current.difficulty) {
      Difficulty.easy => (n / 2.5).floor(),
      Difficulty.medium => (n / 3).floor(),
      Difficulty.hard => (n / 4).floor(),
    }.clamp(1, n - 2);
    final positions = List.generate(n, (i) => i)..shuffle(_rnd);
    _revealed = List.filled(n, false);
    for (final p in positions.take(revealCount)) {
      _revealed[p] = true;
    }
    _filled = List.filled(n, null);
    final missing = [
      for (var i = 0; i < n; i++)
        if (!_revealed[i]) _word[i],
    ];
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final extras = <String>[];
    final extraCount = min(4, 12 - missing.length).clamp(2, 4);
    while (extras.length < extraCount) {
      extras.add(alphabet[_rnd.nextInt(26)]);
    }
    final letters = [...missing, ...extras]..shuffle(_rnd);
    _tiles = [for (var i = 0; i < letters.length; i++) _Tile(i, letters[i])];
    _answered = false;
    _showHint = false;
  }

  bool get _complete {
    for (var i = 0; i < _word.length; i++) {
      if (!_revealed[i] && _filled[i] == null) return false;
    }
    return true;
  }

  String get _guess => String.fromCharCodes([
    for (var i = 0; i < _word.length; i++)
      (_revealed[i]
              ? _word[i]
              : _filled[i] == null
              ? '_'
              : _tiles[_filled[i]!].letter)
          .codeUnitAt(0),
  ]);

  void _placeTile(_Tile t) {
    if (_answered || t.used) return;
    final slot = List.generate(
      _word.length,
      (i) => i,
    ).firstWhere((i) => !_revealed[i] && _filled[i] == null, orElse: () => -1);
    if (slot < 0) return;
    Services.settings.tap();
    setState(() {
      t.used = true;
      _filled[slot] = t.id;
    });
  }

  void _clearSlot(int i) {
    if (_answered || _revealed[i] || _filled[i] == null) return;
    setState(() {
      _tiles[_filled[i]!].used = false;
      _filled[i] = null;
    });
  }

  Future<void> _hint() async {
    if (_answered) return;
    final hidden = [
      for (var i = 0; i < _word.length; i++)
        if (!_revealed[i]) i,
    ];
    if (hidden.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Only one letter left. You can do it!'),
        ),
      );
      return;
    }
    final ok = await SpendCoinsDialog.show(
      context,
      title: 'Need a Hint?',
      icon: Icons.lightbulb_rounded,
      cost: GameConstants.hintCost,
      action: 'to reveal a letter',
      reason: 'Word Guess hint',
    );
    if (!ok || !mounted || _answered) return;
    setState(() {
      _showHint = true;
      final pos = hidden[_rnd.nextInt(hidden.length)];
      // Free any tile in that slot, then consume a tile with that letter.
      if (_filled[pos] != null) {
        _tiles[_filled[pos]!].used = false;
        _filled[pos] = null;
      }
      _revealed[pos] = true;
      final letter = _word[pos];
      final unused = _tiles.where((t) => !t.used && t.letter == letter);
      if (unused.isNotEmpty) {
        unused.first.used = true;
      } else {
        // The matching tile sits in a wrong slot: take it back from there.
        for (var i = 0; i < _word.length; i++) {
          final id = _filled[i];
          if (id != null && _tiles[id].letter == letter && _word[i] != letter) {
            _filled[i] = null; // tile stays "used" as it now fills [pos]
            break;
          }
        }
      }
    });
  }

  void _submit() {
    if (!_complete || _answered) return;
    setState(() {
      _answered = true;
      _points = _s.answer(_guess);
    });
  }

  Future<void> _skip() async {
    if (_answered) return;
    final ok = await SpendCoinsDialog.show(
      context,
      title: 'Skip This Word?',
      icon: Icons.skip_next_rounded,
      cost: GameConstants.skipCost,
      action: 'to skip this word',
      reason: 'Word Guess skip',
    );
    if (!ok || !mounted || _answered) return;
    setState(() {
      _answered = true;
      _points = _s.answer(null);
    });
  }

  void _next() {
    if (_s.isLast) {
      _s.finish(context);
      return;
    }
    setState(() {
      _s.index++;
      _setup();
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _s.current;
    final correct = _answered && _s.answers.last.correct;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await AppDialogs.confirmQuit(context) && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: const Text('Word Guess'),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 12),
              child: CoinBalanceChip(),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
            children: [
              QuizProgressWidget(
                current: _s.index + 1,
                total: _s.questions.length,
              ),
              const SizedBox(height: 16),
              QuestionCard(key: ValueKey(q.id), question: q, label: 'Clue'),
              if (_showHint && q.hint.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    '💡 ${q.hint}',
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
              const SizedBox(height: 22),
              // Word slots.
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _word.length; i++) _slot(i, correct),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '${_word.length} letters · tap a filled box to remove it',
                  style: TextStyle(fontSize: 12, color: context.subtextColor),
                ),
              ),
              const SizedBox(height: 18),
              if (!_answered) ...[
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final t in _tiles) _letterTile(t)],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _hint,
                        icon: const CoinIcon(size: 18),
                        label: Text('Hint -${GameConstants.hintCost}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _skip,
                        icon: const CoinIcon(size: 18),
                        label: Text('Skip -${GameConstants.skipCost}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: _complete ? _submit : null,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Submit'),
                ),
              ] else
                FeedbackPanel(
                  correct: correct,
                  correctAnswer: _word,
                  explanation: q.explanation,
                  points: _points,
                  nextLabel: _s.isLast ? 'See Results' : 'Next Word',
                  onNext: _next,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slot(int i, bool correct) {
    final given = _revealed[i];
    final id = _filled[i];
    final letter = given ? _word[i] : (id == null ? '' : _tiles[id].letter);
    final wrongHere = _answered && !given && letter != _word[i];
    final Color border = _answered
        ? (wrongHere ? AppColors.error : AppColors.success)
        : given
        ? AppColors.primary.withValues(alpha: 0.3)
        : AppColors.primary;
    return GestureDetector(
      onTap: () => _clearSlot(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: _word.length > 8 ? 32 : 40,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: given
              ? AppColors.primary.withValues(alpha: 0.12)
              : context.cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border, width: 2),
        ),
        child: Text(
          _answered && wrongHere ? _word[i] : letter,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: wrongHere
                ? AppColors.error
                : given
                ? AppColors.primaryDark
                : context.textColor,
          ),
        ),
      ),
    );
  }

  Widget _letterTile(_Tile t) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: t.used ? 0.2 : 1,
      child: GestureDetector(
        onTap: () => _placeTile(t),
        child: Container(
          width: 46,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              if (!t.used)
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Text(
            t.letter,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
