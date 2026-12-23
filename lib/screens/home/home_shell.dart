import 'package:material_ui/material_ui.dart';

import '../../services/app_services.dart';
import '../../widgets/common.dart';
import 'home_screen.dart';

/// The home screen with the banner ad at the bottom. Statistics and
/// Settings open from the icons in the home header.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _dailyLogin());
  }

  Future<void> _dailyLogin() async {
    final reward = Services.player.claimDailyLogin();
    if (reward == null || !mounted) return;
    final streak = Services.player.loginStreak;
    await AppDialogs.reward(
      context,
      title: 'Daily Login Reward',
      coins: reward,
      message: streak > 1
          ? 'Day $streak streak! Come back tomorrow for a bigger bonus.'
          : 'Come back tomorrow to start a streak bonus.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: HomeScreen());
  }
}
