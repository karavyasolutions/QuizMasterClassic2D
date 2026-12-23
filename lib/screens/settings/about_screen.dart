import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/question_repository.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cats = CategoryRepository.instance.all;
    final total = cats.fold<int>(
      0,
      (a, c) => a + QuestionRepository.instance.countFor(c.id),
    );
    const features = [
      (
        Icons.category_rounded,
        'Play by Category with Easy, Medium and Hard levels',
      ),
      (Icons.abc_rounded, 'Word Guess for every category'),
      (Icons.rule_rounded, 'True or False for every category'),
      (Icons.local_fire_department_rounded, 'Daily Challenge with streaks'),
      (Icons.shuffle_rounded, 'Mixed Categories'),
      (Icons.casino_rounded, 'Spin & Win daily rewards'),
      (Icons.sports_kabaddi_rounded, 'Local 2-player Battle Mode'),
      (Icons.wifi_off_rounded, 'Works fully offline'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('About Game')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.psychology_alt_rounded,
                  size: 72,
                  color: Colors.white,
                ),
                const Text(
                  'Quiz Master',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text(
                  'Classic 2D · Version 1.0.0',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Text(
                  '${cats.length} categories · $total questions',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final (icon, text) in features)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon, color: AppColors.primary),
              title: Text(text, style: TextStyle(color: context.textColor)),
            ),
          const SizedBox(height: 12),
          Text(
            'Built with Flutter. © 2026 Karavya Solutions.',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.subtextColor),
          ),
        ],
      ),
    );
  }
}
