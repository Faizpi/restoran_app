import 'package:flutter/material.dart';
import '../data/services/preferences_service.dart';

class ThemeProvider extends ChangeNotifier {
  final PreferencesService _preferencesService;

  ThemeProvider({PreferencesService? preferencesService})
    : _preferencesService = preferencesService ?? PreferencesService();

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> loadTheme() async {
    final isDark = await _preferencesService.isDarkMode();
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    await _preferencesService.setDarkMode(_themeMode == ThemeMode.dark);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _preferencesService.setDarkMode(mode == ThemeMode.dark);
    notifyListeners();
  }
}
