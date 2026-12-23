import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../ads/ads.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/question_model.dart';
import '../../services/app_services.dart';
import '../../widgets/common.dart';
import '../../widgets/quiz_progress_widget.dart';
import '../quiz/quiz_widgets.dart';
import 'battle_models.dart';
import 'battle_result_screen.dart';

enum _Phase { handoff, answering, reveal }

/// Local pass-and-play: for each question every player answers in turn
/// (answers hidden), then the correct answer is revealed for both.
class BattleScreen extends StatefulWidget {
  final BattleState state;
  const BattleScreen({super.key, required this.state});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  BattleState get s => widget.state;
  _Phase _phase = _Phase.handoff;
  Timer? _timer;
  int _secondsLeft = 0;

  int get _total => s.current.difficulty.seconds;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _beginTurn() {
    setState(() {
      _phase = _Phase.answering;
      _secondsLeft = _total;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _phase != _Phase.answering) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) _answer(null);
    });
  }

  void _answer(String? option) {
    if (_phase != _Phase.answering) return;
    _timer?.cancel();
    Services.settings.tap();
    final list = s.answers.putIfAbsent(
      s.questionIndex,
      () => List.filled(s.players.length, null),
    );
    list[s.turn] = option;
    final p = s.currentPlayer;
    if (option == s.current.correctAnswer) {
      p.correct++;
      p.score += 10 * (s.current.difficulty.index + 1) + max(0, _secondsLeft);
    }
    setState(() {
      if (s.roundComplete) {
        _phase = _Phase.reveal;
      } else {
        s.turn++;
        _phase = _Phase.handoff;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (s.isLastQuestion) {
      await Ads.onGameFinished();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => BattleResultScreen(state: s)),
      );
      return;
    }
    setState(() {
      s.questionIndex++;
      s.turn = 0;
      _phase = _Phase.handoff;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await AppDialogs.confirm(
              context,
              title: 'End battle?',
              message: 'The battle will be cancelled and scores discarded.',
              confirmLabel: 'End',
              destructive: true,
            ) &&
            context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: const Text('Battle Mode'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              children: [
                _Scoreboard(state: s),
                const SizedBox(height: 14),
                Expanded(
                  child: switch (_phase) {
                    _Phase.handoff => _handoff(),
                    _Phase.answering => _answering(),
                    _Phase.reveal => _reveal(),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _handoff() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              gradient: AppColors.battleGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.phone_android_rounded,
              color: Colors.white,
              size: 54,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Pass the phone to',
            style: TextStyle(fontSize: 16, color: context.subtextColor),
          ),
          Text(
            s.currentPlayer.name,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Question ${s.questionIndex + 1} of ${s.questions.length}',
            style: TextStyle(color: context.subtextColor),
          ),
          if (s.turn > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${s.players[s.turn - 1].name} has answered. No peeking!',
                style: TextStyle(color: context.subtextColor),
              ),
            ),
          const SizedBox(height: 26),
          FilledButton.icon(
            onPressed: _beginTurn,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('I\'m ready'),
          ),
        ],
      ),
    );
  }

  Widget _answering() {
    final q = s.current;
    return ListView(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${s.currentPlayer.name}\'s turn',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ),
            TimerRing(secondsLeft: max(0, _secondsLeft), totalSeconds: _total),
          ],
        ),
        const SizedBox(height: 12),
        QuestionCard(question: q),
        const SizedBox(height: 16),
        for (var i = 0; i < q.options.length; i++)
          OptionTile(
            label: String.fromCharCode(65 + i),
            text: q.options[i],
            state: OptionState.idle,
            onTap: () => _answer(q.options[i]),
          ),
      ],
    );
  }

  Widget _reveal() {
    final q = s.current;
    final given = s.answers[s.questionIndex]!;
    return ListView(
      children: [
        QuestionCard(question: q),
        const SizedBox(height: 14),
        OptionTile(
          label: '✓',
          text: q.correctAnswer,
          state: OptionState.correct,
        ),
        for (var i = 0; i < s.players.length; i++)
          Card(
            child: ListTile(
              leading: Icon(
                given[i] == q.correctAnswer
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: given[i] == q.correctAnswer
                    ? AppColors.success
                    : AppColors.error,
              ),
              title: Text(
                s.players[i].name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(given[i] ?? 'Time ran out'),
            ),
          ),
        if (q.explanation.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              q.explanation,
              style: TextStyle(color: context.subtextColor),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _nextQuestion,
          child: Text(s.isLastQuestion ? 'See Winner' : 'Next Question'),
        ),
      ],
    );
  }
}

class _Scoreboard extends StatelessWidget {
  final BattleState state;
  const _Scoreboard({required this.state});

  @override
  Widget build(BuildContext context) {
    final p = state.players;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: AppColors.battleGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(child: _side(p[0], CrossAxisAlignment.start)),
              const Text(
                'VS',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                ),
              ),
              Expanded(child: _side(p[1], CrossAxisAlignment.end)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        QuizProgressWidget(
          current: state.questionIndex + 1,
          total: state.questions.length,
        ),
      ],
    );
  }

  Widget _side(BattlePlayer pl, CrossAxisAlignment align) => Column(
    crossAxisAlignment: align,
    children: [
      Text(
        pl.name,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      Text(
        '${pl.score}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}
