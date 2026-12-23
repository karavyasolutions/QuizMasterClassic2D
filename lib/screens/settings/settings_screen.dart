import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../services/app_services.dart';
import '../../services/settings_service.dart';
import '../../widgets/common.dart';
import '../profile/profile_screen.dart';
import 'about_screen.dart';
import 'coin_history_screen.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          Services.settings,
          Services.player,
          Services.coins,
        ]),
        builder: (context, _) {
          final s = Services.settings;
          final lang = SettingsService.languages.firstWhere(
            (l) => l.code == s.languageCode,
            orElse: () => SettingsService.languages.first,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              _Group(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.12,
                      ),
                      child: Text(
                        Services.player.avatar,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                    title: Text(
                      Services.player.name,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      'Level ${Services.player.level} · View profile & achievements',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Nav.push(context, const ProfileScreen()),
                  ),
                ],
              ),
              const _Label('Game'),
              _Group(
                children: [
                  SwitchListTile(
                    secondary: const _Ic(Icons.volume_up_rounded),
                    title: const Text('Sound'),
                    value: s.sound,
                    onChanged: s.setSound,
                  ),
                  SwitchListTile(
                    secondary: const _Ic(Icons.vibration_rounded),
                    title: const Text('Vibration'),
                    value: s.vibration,
                    onChanged: s.setVibration,
                  ),
                  ListTile(
                    leading: const _Ic(Icons.dark_mode_rounded),
                    title: const Text('Theme'),
                    trailing: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded, size: 18),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded, size: 18),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded, size: 18),
                        ),
                      ],
                      selected: {s.themeMode},
                      onSelectionChanged: (v) => s.setThemeMode(v.first),
                    ),
                  ),
                  ListTile(
                    leading: const _Ic(Icons.translate_rounded),
                    title: const Text('Language'),
                    subtitle: Text(lang.name),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _pickLanguage(context),
                  ),
                ],
              ),
              const _Label('Coins'),
              _Group(
                children: [
                  ListTile(
                    leading: const _Ic(Icons.receipt_long_rounded),
                    title: const Text('Coin History'),
                    subtitle: Text('Balance: ${Services.coins.balance} coins'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Nav.push(context, const CoinHistoryScreen()),
                  ),
                ],
              ),
              const _Label('About'),
              _Group(
                children: [
                  ListTile(
                    leading: const _Ic(Icons.privacy_tip_rounded),
                    title: const Text('Privacy Policy'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Nav.push(context, const PrivacyPolicyScreen()),
                  ),
                  ListTile(
                    leading: const _Ic(Icons.info_rounded),
                    title: const Text('About Game'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Nav.push(context, const AboutScreen()),
                  ),
                ],
              ),
              const _Label('Danger zone'),
              _Group(
                children: [
                  ListTile(
                    leading: const _Ic(
                      Icons.restart_alt_rounded,
                      color: AppColors.error,
                    ),
                    title: const Text(
                      'Reset Progress',
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'Deletes coins, stats, progress and settings',
                    ),
                    onTap: () => _reset(context),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
            for (final l in SettingsService.languages)
              ListTile(
                enabled: l.available,
                title: Text(l.name),
                subtitle: l.available ? null : const Text('Coming soon'),
                trailing: Services.settings.languageCode == l.code
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  Services.settings.setLanguage(l.code);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Reset all progress?',
      message: 'This permanently deletes your coins, coin history, stats, category progress, statistics and settings. This cannot be undone.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (!ok) return;
    await Services.resetProgress();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Progress has been reset.'),
        ),
      );
    }
  }
}

class _Label extends StatelessWidget {
  final String t;
  const _Label(this.t);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 20, 6, 8),
    child: Text(
      t.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: context.subtextColor,
      ),
    ),
  );
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.cardColor,
      borderRadius: BorderRadius.circular(20),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

class _Ic extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _Ic(this.icon, {this.color = AppColors.primary});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: color, size: 22),
  );
}
