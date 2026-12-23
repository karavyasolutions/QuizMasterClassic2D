import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper over SharedPreferences. All game data is stored on-device.
class StorageService {
  StorageService._(this._prefs);
  static late StorageService instance;

  final SharedPreferences _prefs;

  static Future<void> init() async {
    instance = StorageService._(await SharedPreferences.getInstance());
  }

  int getInt(String key, [int fallback = 0]) => _prefs.getInt(key) ?? fallback;
  bool getBool(String key, [bool fallback = false]) =>
      _prefs.getBool(key) ?? fallback;
  String? getString(String key) => _prefs.getString(key);

  Future<void> setInt(String key, int v) => _prefs.setInt(key, v);
  Future<void> setBool(String key, bool v) => _prefs.setBool(key, v);
  Future<void> setString(String key, String v) => _prefs.setString(key, v);

  dynamic getJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null; // corrupted value: treat as missing
    }
  }

  Future<void> setJson(String key, Object value) =>
      _prefs.setString(key, jsonEncode(value));

  Future<void> clearAll() => _prefs.clear();
}
