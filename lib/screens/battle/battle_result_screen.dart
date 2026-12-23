import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../services/app_services.dart';
import '../../widgets/primary_button.dart';
import 'battle_models.dart';
import '../game_launcher.dart';

class BattleResultScreen extends StatefulWidget {
  final BattleState state;
  const BattleResultScreen({super.key, required this.state});

  @override
  State<BattleResultScreen> createState() => _BattleResultScreenState();
}

class _BattleResultScreenState extends State<BattleResultScreen> {
  @override
  void initState() {
    super.initState();
    Services.player.recordBattle();
  }

  @override
  Widget build(BuildContext context) {
    final players = [...widget.state.players]
      ..sort((a, b) => b.score.compareTo(a.score));
    final tie = players[0].score == players[1].score;
    final total = widget.state.questions.length;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Icon(
                tie ? Icons.handshake_rounded : Icons.emoji_events_rounded,
                size: 120,
                color: AppColors.gold,
              ),
            ),
            Text(
              tie ? 'It\'s a tie!' : '${players[0].name} wins!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: context.textColor,
              ),
            ),
            const SizedBox(height: 24),
            for (var i = 0; i < players.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: i == 0 && !tie ? AppColors.battleGradient : null,
                  color: i == 0 && !tie ? null : context.cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(
                      i == 0 && !tie ? '🏆' : '🎖️',
                      style: const TextStyle(fontSize: 30),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            players[i].name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: i == 0 && !tie
                                  ? Colors.white
                                  : context.textColor,
                            ),
                          ),
                          Text(
                            '${players[i].correct}/$total correct',
                            style: TextStyle(
                              color: i == 0 && !tie
                                  ? Colors.white70
                                  : context.subtextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${players[i].score}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: i == 0 && !tie
                            ? Colors.white
                            : context.textColor,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Rematch',
              icon: Icons.replay_rounded,
              gradient: AppColors.battleGradient,
              onPressed: () => GameLauncher.startBattle(
                context,
                widget.state.config,
                widget.state.players[0].name,
                widget.state.players[1].name,
                replace: true,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Nav.popToHome(context),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
