import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class AlarmService {

  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  // ---------------- INIT ----------------
  static Future<void> init() async {

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings);

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
  }

  // ---------------- SCHEDULE MEDICINE ----------------
  static Future<void> scheduleMedicine({
    required int medicineId,
    required String name,
    required String description,
    required List<String> times,
  }) async {

    for (int i = 0; i < times.length; i++) {

      final parts = times[i].split(":");
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      final notificationId = medicineId * 10 + i;

      final now = tz.TZDateTime.now(tz.local);

      tz.TZDateTime scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // If time already passed today → schedule tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notifications.zonedSchedule(
        notificationId,
        name,
        description,
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'medicine_channel',
            'Medicine Channel',
            channelDescription: 'Daily medicine reminders',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),

        // ✅ IMPORTANT FIX FOR ANDROID 12+
        androidScheduleMode:
        AndroidScheduleMode.inexactAllowWhileIdle,

        matchDateTimeComponents:
        DateTimeComponents.time,

        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  // ---------------- CANCEL SINGLE MEDICINE ----------------
  static Future<void> cancelMedicine(
      int medicineId, int count) async {

    for (int i = 0; i < count; i++) {
      await _notifications.cancel(medicineId * 10 + i);
    }
  }

  // ---------------- CANCEL ALL ----------------
  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}