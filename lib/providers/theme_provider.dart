import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = "theme_mode";

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  /// Initialize theme on app start
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_themeKey);

    if (savedTheme == "light") {
      _themeMode = ThemeMode.light;
    } else if (savedTheme == "dark") {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }

    notifyListeners();
  }

  /// Toggle Light/Dark
  Future<void> toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();

    if (isDark) {
      _themeMode = ThemeMode.dark;
      await prefs.setString(_themeKey, "dark");
    } else {
      _themeMode = ThemeMode.light;
      await prefs.setString(_themeKey, "light");
    }

    notifyListeners();
  }

  /// Set System Theme
  Future<void> setSystemTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = ThemeMode.system;
    await prefs.setString(_themeKey, "system");
    notifyListeners();
  }

  bool get isDarkMode => _themeMode == ThemeMode.dark;
}
