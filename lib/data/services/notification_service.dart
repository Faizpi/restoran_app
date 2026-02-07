import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'restaurant_api_service.dart';

class NotificationService {
  static NotificationService? _instance;
  static FlutterLocalNotificationsPlugin? _notifications;

  NotificationService._internal();

  factory NotificationService() {
    _instance ??= NotificationService._internal();
    return _instance!;
  }

  FlutterLocalNotificationsPlugin get notifications {
    _notifications ??= FlutterLocalNotificationsPlugin();
    return _notifications!;
  }

  Future<void> init() async {
    tz.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitializationSettings,
          iOS: iosInitializationSettings,
        );

    await notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification tapped
      },
    );
  }

  Future<bool> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin = notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      final bool? granted = await androidPlugin
          .requestNotificationsPermission();
      return granted ?? false;
    }

    return true;
  }

  Future<void> scheduleDailyReminder() async {
    await cancelDailyReminder();

    String title = 'Lunch Time!';
    String body = 'Check out restaurants for your lunch today!';

    try {
      final apiService = RestaurantApiService();
      final restaurants = await apiService.getRestaurantList();
      if (restaurants.isNotEmpty) {
        final random = Random();
        final restaurant = restaurants[random.nextInt(restaurants.length)];
        title = 'Time for Lunch!';
        body = 'How about trying ${restaurant.name} in ${restaurant.city}?';
      }
    } catch (e) {
      // Use default message if API fails
    }

    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'daily_reminder_channel',
          'Daily Reminder',
          channelDescription: 'Daily lunch reminder notification',
          importance: Importance.high,
          priority: Priority.high,
          ticker: 'Restaurant Reminder',
        );

    const DarwinNotificationDetails iosNotificationDetails =
        DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );

    await notifications.zonedSchedule(
      0,
      title,
      body,
      _nextInstanceOf11AM(),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  tz.TZDateTime _nextInstanceOf11AM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      11,
      0,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  Future<void> cancelDailyReminder() async {
    await notifications.cancel(0);
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'instant_channel',
          'Instant Notification',
          channelDescription: 'Instant notification channel',
          importance: Importance.high,
          priority: Priority.high,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );

    await notifications.show(id, title, body, notificationDetails);
  }
}
