import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/game_constants.dart';
import '../../models/game_mode.dart';
import '../../models/question_model.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/common.dart';
import '../../widgets/quiz_progress_widget.dart';
import '../../widgets/spend_coins_dialog.dart';
import '../game_session.dart';
import 'quiz_widgets.dart';

/// Multiple-choice quiz used by Category Quiz, Mixed Categories and the
/// Daily Challenge. Includes timer and coin-based lifelines.
class QuizScreen extends StatefulWidget {
  final GameConfig config;
  final List<Question> questions;
  const QuizScreen({super.key, required this.config, required this.questions});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final GameSession _s = GameSession(widget.config, widget.questions);
  Timer? _timer;
  int _secondsLeft = 0;
  int _totalSeconds = 0;
  String? _selected;
  bool _answered = false;
  bool _timedOut = false;
  int _lastPoints = 0;
  final Set<String> _hidden = {};
  bool _usedFifty = false, _usedTime = false, _usedSkip = false;
  bool _frozen = false;
  bool _paused = false; // timer holds while the coin popup is open

  @override
  void initState() {
    super.initState();
    _startQuestion();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startQuestion() {
    _timer?.cancel();
    _selected = null;
    _answered = false;
    _timedOut = false;
    _frozen = false;
    _hidden.clear();
    _totalSeconds = _s.current.difficulty.seconds;
    _secondsLeft = _totalSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _answered || _paused) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        _timedOut = true;
        _submit(null);
      }
    });
  }

  void _submit(String? option) {
    if (_answered) return;
    _timer?.cancel();
    setState(() {
      _answered = true;
      _selected = option;
      _lastPoints = _s.answer(option, secondsLeft: max(0, _secondsLeft));
    });
  }

  void _next() {
    if (_s.isLast) {
      _s.finish(context);
      return;
    }
    setState(() {
      _s.index++;
      _startQuestion();
    });
  }

  /// Shows the confirmation popup; the timer is paused while it is open.
  Future<bool> _pay({
    required int cost,
    required String reason,
    required String title,
    required IconData icon,
    required String action,
  }) async {
    if (_answered) return false;
    _paused = true;
    final ok = await SpendCoinsDialog.show(
      context,
      title: title,
      icon: icon,
      cost: cost,
      action: action,
      reason: reason,
    );
    _paused = false;
    return ok && mounted && !_answered;
  }

  Future<void> _fiftyFifty() async {
    if (!await _pay(
      cost: GameConstants.fiftyFiftyCost,
      reason: 'Lifeline: 50:50',
      title: 'Use 50:50?',
      icon: Icons.filter_2_rounded,
      action: 'to remove two wrong answers',
    )) {
      return;
    }
    final wrong =
        _s.current.options.where((o) => o != _s.current.correctAnswer).toList()
          ..shuffle();
    setState(() {
      _usedFifty = true;
      _hidden.addAll(wrong.take(2));
    });
  }

  Future<void> _extraTime() async {
    if (!await _pay(
      cost: GameConstants.extraTimeCost,
      reason: 'Lifeline: +time',
      title: 'Need More Time?',
      icon: Icons.more_time_rounded,
      action: 'for +${GameConstants.extraTimeSeconds} seconds',
    )) {
      return;
    }
    setState(() {
      _usedTime = true;
      _frozen = true;
      _secondsLeft += GameConstants.extraTimeSeconds;
      _totalSeconds = max(_totalSeconds, _secondsLeft);
    });
  }

  Future<void> _skip() async {
    if (!await _pay(
      cost: GameConstants.skipCost,
      reason: 'Lifeline: skip',
      title: 'Skip Question?',
      icon: Icons.skip_next_rounded,
      action: 'to skip this question',
    )) {
      return;
    }
    if (!mounted) return;
    _timer?.cancel();
    _usedSkip = true;
    _s.skip();
    if (_s.isLast) {
      _s.finish(context);
    } else {
      setState(() {
        _s.index++;
        _startQuestion();
      });
    }
  }

  OptionState _stateFor(String o) {
    if (_hidden.contains(o)) return OptionState.hidden;
    if (!_answered) return OptionState.idle;
    if (o == _s.current.correctAnswer) return OptionState.correct;
    if (o == _selected) return OptionState.wrong;
    return OptionState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    final q = _s.current;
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
          title: Text(widget.config.mode.title),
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
              Row(
                children: [
                  Expanded(
                    child: QuizProgressWidget(
                      current: _s.index + 1,
                      total: _s.questions.length,
                    ),
                  ),
                  const SizedBox(width: 14),
                  TimerRing(
                    secondsLeft: max(0, _secondsLeft),
                    totalSeconds: _totalSeconds,
                    frozen: _frozen,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: QuestionCard(key: ValueKey(q.id), question: q),
              ),
              const SizedBox(height: 18),
              for (var i = 0; i < q.options.length; i++)
                OptionTile(
                  label: String.fromCharCode(65 + i),
                  text: q.options[i],
                  state: _stateFor(q.options[i]),
                  onTap: _answered ? null : () => _submit(q.options[i]),
                ),
              if (!_answered) ...[
                if (q.hint.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '💡 ${q.hint}',
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ),
                Row(
                  children: [
                    LifelineButton(
                      icon: Icons.filter_2_rounded,
                      label: '50:50',
                      cost: GameConstants.fiftyFiftyCost,
                      used: _usedFifty,
                      onTap: _fiftyFifty,
                    ),
                    const SizedBox(width: 8),
                    LifelineButton(
                      icon: Icons.more_time_rounded,
                      label: '+${GameConstants.extraTimeSeconds}s',
                      cost: GameConstants.extraTimeCost,
                      used: _usedTime,
                      onTap: _extraTime,
                    ),
                    const SizedBox(width: 8),
                    LifelineButton(
                      icon: Icons.skip_next_rounded,
                      label: 'Skip',
                      cost: GameConstants.skipCost,
                      used: _usedSkip,
                      onTap: _skip,
                    ),
                  ],
                ),
              ] else
                FeedbackPanel(
                  correct: _s.answers.last.correct,
                  timedOut: _timedOut,
                  correctAnswer: q.correctAnswer,
                  explanation: q.explanation,
                  points: _lastPoints,
                  nextLabel: _s.isLast ? 'See Results' : 'Next Question',
                  onNext: _next,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
