import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static PreferencesService? _instance;
  static SharedPreferences? _preferences;

  PreferencesService._internal();

  factory PreferencesService() {
    _instance ??= PreferencesService._internal();
    return _instance!;
  }

  static const String _keyThemeMode = 'theme_mode';
  static const String _keyDailyReminder = 'daily_reminder';

  Future<SharedPreferences> get preferences async {
    _preferences ??= await SharedPreferences.getInstance();
    return _preferences!;
  }

  Future<bool> isDarkMode() async {
    final prefs = await preferences;
    return prefs.getBool(_keyThemeMode) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await preferences;
    await prefs.setBool(_keyThemeMode, value);
  }

  Future<bool> isDailyReminderEnabled() async {
    final prefs = await preferences;
    return prefs.getBool(_keyDailyReminder) ?? false;
  }

  Future<void> setDailyReminder(bool value) async {
    final prefs = await preferences;
    await prefs.setBool(_keyDailyReminder, value);
  }
}
