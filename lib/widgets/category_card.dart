import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'common.dart';
import '../models/category_model.dart';

/// Round gradient category icon.
class CategoryIcon extends StatelessWidget {
  final QuizCategory category;
  final double size;
  const CategoryIcon(this.category, {super.key, this.size = 52});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: category.gradient,
        boxShadow: [
          BoxShadow(
            color: category.colors.last.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(category.icon, color: Colors.white, size: size * 0.52),
    );
  }
}

/// Compact card used in the Home "Play by Category" grid.
class CategoryGridCard extends StatelessWidget {
  final QuizCategory category;
  final VoidCallback onTap;
  const CategoryGridCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.3 : 0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 2, 10),
            child: Row(
              children: [
                CategoryIcon(category, size: 40),
                const SizedBox(width: 9),
                Expanded(
                  child: FitWordsText(
                    category.name,
                    maxLines: 3,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      height: 1.1,
                      color: context.textColor,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Wider list card used on the All Categories screen.
class CategoryListCard extends StatelessWidget {
  final QuizCategory category;
  final int questionCount;
  final int stars;
  final VoidCallback onTap;
  final VoidCallback onPlay;

  const CategoryListCard({
    super.key,
    required this.category,
    required this.questionCount,
    required this.stars,
    required this.onTap,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CategoryIcon(category, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: context.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.subtextColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.help_outline_rounded,
                          size: 14,
                          color: context.subtextColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '$questionCount Qs',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.subtextColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        for (var i = 0; i < 3; i++)
                          Icon(
                            i < stars
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 16,
                            color: const Color(0xFFFFB020),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: onPlay,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Play'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient icon used for the "Mixed Categories" entry.
class MixedIcon extends StatelessWidget {
  final double size;
  const MixedIcon({super.key, this.size = 52});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        colors: [Color(0xFF3949AB), Color(0xFF8E24AA), Color(0xFFE91E63)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Icon(Icons.shuffle_rounded, color: Colors.white, size: size * 0.52),
  );
}

/// "Mixed Categories" card at the top of the All Categories (MCQ) list.
class MixedCategoriesCard extends StatelessWidget {
  final String subtitle;
  final VoidCallback onTap;
  const MixedCategoriesCard({
    super.key,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const MixedIcon(size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mixed Categories',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: context.textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.subtextColor,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: onTap,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Play'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Mixed Categories" tile in the Word Guess / True or False picker:
/// selects (or clears) every category at once.
class MixedCategoriesTile extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  const MixedCategoriesTile({
    super.key,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF8B3FE0);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? primary.withValues(alpha: 0.1) : context.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? primary : Colors.transparent,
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
                  const MixedIcon(size: 46),
                  const SizedBox(height: 8),
                  Text(
                    'Mixed Categories',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      height: 1.1,
                      color: context.textColor,
                    ),
                  ),
                  Text(
                    'All topics',
                    style: TextStyle(fontSize: 11, color: context.subtextColor),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? primary : Colors.grey.shade400,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
