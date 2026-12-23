import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/game_mode.dart';
import '../../models/question_model.dart';
import '../../widgets/coin_widget.dart';
import '../../widgets/common.dart';
import '../../widgets/quiz_progress_widget.dart';
import '../game_session.dart';
import '../quiz/quiz_widgets.dart';

/// True or False: one statement at a time, timed, with explanations.
class TrueFalseScreen extends StatefulWidget {
  final GameConfig config;
  final List<Question> questions;
  const TrueFalseScreen({
    super.key,
    required this.config,
    required this.questions,
  });

  @override
  State<TrueFalseScreen> createState() => _TrueFalseScreenState();
}

class _TrueFalseScreenState extends State<TrueFalseScreen> {
  late final GameSession _s = GameSession(widget.config, widget.questions);
  Timer? _timer;
  int _secondsLeft = 0;
  String? _given;
  bool _answered = false;
  bool _timedOut = false;
  int _points = 0;

  int get _total => _s.current.difficulty.seconds - 5;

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
    _given = null;
    _answered = false;
    _timedOut = false;
    _secondsLeft = _total;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _answered) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        _timedOut = true;
        _answer(null);
      }
    });
  }

  void _answer(String? v) {
    if (_answered) return;
    _timer?.cancel();
    setState(() {
      _answered = true;
      _given = v;
      _points = _s.answer(v, secondsLeft: max(0, _secondsLeft));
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

  Widget _tfButton(String value, Color color, IconData icon) {
    final isCorrect = _s.current.correctAnswer == value;
    final chosen = _given == value;
    final faded = _answered && !isCorrect && !chosen;
    return Expanded(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: faded ? 0.35 : 1,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 200),
          scale: _answered && isCorrect ? 1.04 : 1,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(24),
              border: _answered && (isCorrect || chosen)
                  ? Border.all(color: Colors.white, width: 4)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: _answered ? null : () => _answer(value),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 44),
                    const SizedBox(height: 4),
                    Text(
                      value.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    if (_answered && isCorrect)
                      const Text(
                        'Correct answer',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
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
          title: const Text('True or False'),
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
                    totalSeconds: _total,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: QuestionCard(
                  key: ValueKey(q.id),
                  question: q,
                  label: 'Fact or fiction?',
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  _tfButton(
                    'True',
                    AppColors.success,
                    Icons.check_circle_rounded,
                  ),
                  const SizedBox(width: 14),
                  _tfButton('False', AppColors.error, Icons.cancel_rounded),
                ],
              ),
              const SizedBox(height: 20),
              if (_answered)
                FeedbackPanel(
                  correct: _s.answers.last.correct,
                  timedOut: _timedOut,
                  correctAnswer: q.correctAnswer.toUpperCase(),
                  explanation: q.explanation,
                  points: _points,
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
