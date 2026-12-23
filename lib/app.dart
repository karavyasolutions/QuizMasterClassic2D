import 'package:material_ui/material_ui.dart';

import 'ads/banner_ad_widget.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'services/app_services.dart';

class QuizVerseApp extends StatelessWidget {
  const QuizVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Services.settings,
      builder: (context, _) => MaterialApp(
        title: 'Quiz Master Classic 2D',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: Services.settings.themeMode,
        home: const SplashScreen(),
        builder: (context, child) => AppBannerFrame(child: child!),
      ),
    );
  }
}
