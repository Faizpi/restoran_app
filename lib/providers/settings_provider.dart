import 'package:flutter/material.dart';
import '../data/services/notification_service.dart';
import '../data/services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  final PreferencesService _preferencesService;
  final NotificationService _notificationService;

  SettingsProvider({
    PreferencesService? preferencesService,
    NotificationService? notificationService,
  }) : _preferencesService = preferencesService ?? PreferencesService(),
       _notificationService = notificationService ?? NotificationService();

  bool _isDailyReminderEnabled = false;
  bool get isDailyReminderEnabled => _isDailyReminderEnabled;

  Future<void> loadSettings() async {
    _isDailyReminderEnabled = await _preferencesService
        .isDailyReminderEnabled();
    notifyListeners();
  }

  Future<void> setDailyReminder(bool value) async {
    _isDailyReminderEnabled = value;
    await _preferencesService.setDailyReminder(value);

    if (value) {
      await _notificationService.requestPermissions();
      await _notificationService.scheduleDailyReminder();
    } else {
      await _notificationService.cancelDailyReminder();
    }

    notifyListeners();
  }
}
