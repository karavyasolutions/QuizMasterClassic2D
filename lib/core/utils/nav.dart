import 'package:material_ui/material_ui.dart';

/// Navigation helpers with a consistent slide/fade transition.
class Nav {
  Nav._();

  static Route<T> route<T>(Widget page) => PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, anim, _, child) {
          final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween(begin: const Offset(0.06, 0), end: Offset.zero)
                  .animate(curved),
              child: child,
            ),
          );
        },
      );

  static Future<T?> push<T>(BuildContext context, Widget page) =>
      Navigator.of(context).push<T>(route(page));

  static Future<T?> replace<T>(BuildContext context, Widget page) =>
      Navigator.of(context).pushReplacement<T, Object?>(route(page));

  static void popToHome(BuildContext context) =>
      Navigator.of(context).popUntil((r) => r.isFirst);
}
