import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'storage_service.dart';

class AppLanguage {
  final String code;
  final String name;
  final bool available;
  const AppLanguage(this.code, this.name, this.available);
}

/// User preferences plus sound / vibration feedback helpers.
class SettingsService extends ChangeNotifier {
  static const languages = [
    AppLanguage('en', 'English', true),
    AppLanguage('hi', 'हिन्दी (Hindi)', false),
    AppLanguage('es', 'Español (Spanish)', false),
    AppLanguage('fr', 'Français (French)', false),
  ];

  final StorageService _store;
  SettingsService(this._store);

  bool get sound => _store.getBool('settings.sound', true);
  bool get vibration => _store.getBool('settings.vibration', true);
  String get languageCode => _store.getString('settings.lang') ?? 'en';

  ThemeMode get themeMode => switch (_store.getString('settings.theme')) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      };

  Future<void> setSound(bool v) async {
    await _store.setBool('settings.sound', v);
    notifyListeners();
  }

  Future<void> setVibration(bool v) async {
    await _store.setBool('settings.vibration', v);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode m) async {
    await _store.setString('settings.theme', m.name);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    await _store.setString('settings.lang', code);
    notifyListeners();
  }

  // ---- Feedback ----
  void tap() {
    if (sound) SystemSound.play(SystemSoundType.click);
    if (vibration) HapticFeedback.selectionClick();
  }

  void correct() {
    if (sound) SystemSound.play(SystemSoundType.click);
    if (vibration) HapticFeedback.lightImpact();
  }

  void wrong() {
    if (sound) SystemSound.play(SystemSoundType.alert);
    if (vibration) HapticFeedback.heavyImpact();
  }

  void reload() => notifyListeners();
}
