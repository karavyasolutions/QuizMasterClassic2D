import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../services/app_services.dart';
import '../../services/player_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _edit(BuildContext context) async {
    final p = Services.player;
    final ctrl = TextEditingController(text: p.name);
    var avatar = p.avatarIndex;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Edit Profile',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                maxLength: 16,
                decoration: InputDecoration(
                  labelText: 'Player name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < PlayerService.avatars.length; i++)
                    GestureDetector(
                      onTap: () => setSheet(() => avatar = i),
                      child: Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(
                            alpha: avatar == i ? 0.2 : 0.06,
                          ),
                          border: Border.all(
                            color: avatar == i
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: Text(
                          PlayerService.avatars[i],
                          style: const TextStyle(fontSize: 26),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (saved == true) await p.setProfile(ctrl.text, avatar);
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Services.player,
      builder: (context, _) {
        final p = Services.player;
        final s = p.stats;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            actions: [
              IconButton(
                onPressed: () => _edit(context),
                icon: const Icon(Icons.edit_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _edit(context),
                      child: CircleAvatar(
                        radius: 44,
                        backgroundColor: Colors.white,
                        child: Text(
                          p.avatar,
                          style: const TextStyle(fontSize: 46),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      p.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'Level ${p.level} · ${s.totalScore} points',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: p.levelProgress,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.gold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.15,
                children: [
                  _StatTile('${s.gamesPlayed}', 'Games'),
                  _StatTile('${(s.accuracy * 100).round()}%', 'Accuracy'),
                  _StatTile('${s.correctAnswers}', 'Correct'),
                  _StatTile('${s.bestStreak}', 'Best streak'),
                  _StatTile('${p.loginStreak}', 'Login streak'),
                  _StatTile('${Services.coins.balance}', 'Coins'),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Achievements (${p.unlockedAchievements}/${PlayerService.achievements.length})',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: context.textColor,
                ),
              ),
              const SizedBox(height: 10),
              for (final a in PlayerService.achievements)
                Builder(
                  builder: (context) {
                    final v = a.progress(s).clamp(0, a.target);
                    final done = v >= a.target;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: done
                              ? AppColors.gold.withValues(alpha: 0.2)
                              : Colors.grey.withValues(alpha: 0.15),
                          child: Icon(
                            done
                                ? Icons.emoji_events_rounded
                                : Icons.lock_rounded,
                            color: done ? AppColors.gold : Colors.grey,
                          ),
                        ),
                        title: Text(
                          a.title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.description),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: v / a.target,
                              borderRadius: BorderRadius.circular(6),
                              backgroundColor: AppColors.primary.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ],
                        ),
                        trailing: Text(
                          '$v/${a.target}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  const _StatTile(this.value, this.label);

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.cardColor,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.subtextColor),
        ),
      ],
    ),
  );
}
