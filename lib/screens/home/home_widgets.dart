import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class QuickPlayCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color tint;
  final Widget art;
  final VoidCallback onTap;

  const QuickPlayCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.art,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = context.isDark
        ? Color.lerp(tint, AppColors.darkSurface, 0.82)!
        : tint;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bg, context.isDark ? AppColors.darkSurface : Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.7),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child: Column(
              children: [
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(
                      alpha: context.isDark ? 0.08 : 0.8,
                    ),
                  ),
                  child: Center(child: art),
                ),
                const Spacer(),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                      color: context.isDark
                          ? Colors.white
                          : const Color(0xFF1E2A55),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: context.subtextColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stacked A/B/C letter blocks.
class WordBlocksArt extends StatelessWidget {
  const WordBlocksArt({super.key});

  Widget _block(String l, Color c) => Container(
    width: 24,
    height: 24,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: c,
      borderRadius: BorderRadius.circular(6),
      boxShadow: const [BoxShadow(color: Colors.black26, offset: Offset(0, 2))],
    ),
    child: Text(
      l,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w900,
        fontSize: 15,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _block('A', const Color(0xFF1E88E5)),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _block('B', const Color(0xFFFF7043)),
            const SizedBox(width: 2),
            _block('C', const Color(0xFFFFA726)),
          ],
        ),
      ],
    );
  }
}

/// Red cross + green check.
class TrueFalseArt extends StatelessWidget {
  const TrueFalseArt({super.key});

  @override
  Widget build(BuildContext context) {
    Widget dot(IconData i, Color c) => Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
      ),
      child: Icon(i, color: Colors.white, size: 20),
    );
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: dot(Icons.close_rounded, AppColors.error),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: dot(Icons.check_rounded, AppColors.success),
          ),
        ],
      ),
    );
  }
}

/// 2x2 answer bubbles with one marked correct.
class McqArt extends StatelessWidget {
  const McqArt({super.key});

  @override
  Widget build(BuildContext context) {
    Widget b(String l, Color c) => Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Colors.black26, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        l,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            b('A', const Color(0xFF5C6BC0)),
            const SizedBox(width: 4),
            b('B', AppColors.success),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            b('C', const Color(0xFF5C6BC0)),
            const SizedBox(width: 4),
            b('D', const Color(0xFF5C6BC0)),
          ],
        ),
      ],
    );
  }
}
