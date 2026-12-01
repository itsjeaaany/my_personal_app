import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App settings saved on the phone (not in Firebase):
/// theme, "ask before opening links", intro seen, buddy picked before sign up.
class SettingsViewModel extends ChangeNotifier {
  late SharedPreferences _prefs;

  ThemeMode themeMode = ThemeMode.light;
  bool confirmLinks = true;
  bool seenIntro = false;
  String pendingBuddy = 'nestie';

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    themeMode = switch (_prefs.getString('theme')) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    confirmLinks = _prefs.getBool('confirmLinks') ?? true;
    seenIntro = _prefs.getBool('seenIntro') ?? false;
    pendingBuddy = _prefs.getString('buddy') ?? 'nestie';
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await _prefs.setString('theme', mode.name);
  }

  Future<void> setConfirmLinks(bool value) async {
    confirmLinks = value;
    notifyListeners();
    await _prefs.setBool('confirmLinks', value);
  }

  Future<void> markIntroSeen() async {
    seenIntro = true;
    await _prefs.setBool('seenIntro', true);
  }

  Future<void> setPendingBuddy(String id) async {
    pendingBuddy = id;
    notifyListeners();
    await _prefs.setString('buddy', id);
  }
}
