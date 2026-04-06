import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestSoundPermission: true,
      requestBadgePermission: true,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iOSSettings,
    );

    await _notifications.initialize(settings);
    await _requestPermissions();
    _initialized = true;
  }

  static Future<void> _requestPermissions() async {
    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

  static Future<void> scheduleWarning({
    required DateTime scheduledTime,
    required String message,
  }) async {
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);
    if (!tzTime.isAfter(tz.TZDateTime.now(tz.local))) return;

    const androidDetails = AndroidNotificationDetails(
      'parking_reminder',
      'Parking Reminder',
      channelDescription: 'Alerts when parking time is about to expire',
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'Parking expires soon',
    );
    const iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await _notifications.zonedSchedule(
      0,
      '⏰ Parking Expiring Soon!',
      message,
      tzTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );

    // Save scheduled time so we can show it
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notif_scheduled_for', scheduledTime.toIso8601String());
  }

  static Future<void> cancelNotification() async {
    await _notifications.cancel(0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('notif_scheduled_for');
  }
}
