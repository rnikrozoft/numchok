import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class EngagementNotificationService {
  EngagementNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _baseId = 45000;
  static const bool _debugFastSchedule = true;
  static Duration get _interval => kDebugMode && _debugFastSchedule
      ? const Duration(seconds: 10)
      : const Duration(minutes: 45);
  static int get _scheduledCount => kDebugMode && _debugFastSchedule
      ? 90 // ~15 minutes ahead for quick test cycles.
      : 60; // ~45 hours ahead on iOS limits.

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        'reengage_45m',
        'Re-engagement',
        channelDescription: 'Invite users back every 45 minutes',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );

  static const DarwinNotificationDetails _darwinDetails =
      DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

  static Future<void> initializeAndSchedule() async {
    tz.initializeTimeZones();

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
    );

    await _plugin.initialize(settings: initSettings);

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await _reschedule45MinuteNotifications();
  }

  static Future<void> disableAllNotificationsTemporarily() async {
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings: initSettings);
    await _plugin.cancelAll();
  }

  static Future<void> scheduleTestNotificationIn5Seconds() async {
    final scheduleAt = DateTime.now().add(const Duration(seconds: 5));
    final scheduleTz = tz.TZDateTime.from(scheduleAt, tz.local);
    await _plugin.zonedSchedule(
      id: _baseId + 999,
      title: 'Test notify (5s)',
      body: 'ถ้าเห็นอันนี้ แปลว่าระบบ noti ทำงานแล้ว',
      scheduledDate: scheduleTz,
      notificationDetails: const NotificationDetails(
        android: _androidDetails,
        iOS: _darwinDetails,
        macOS: _darwinDetails,
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> _reschedule45MinuteNotifications() async {
    for (int i = 0; i < _scheduledCount; i++) {
      await _plugin.cancel(id: _baseId + i);
    }

    final now = DateTime.now();
    for (int i = 0; i < _scheduledCount; i++) {
      final scheduleAt = now.add(_interval * (i + 1));
      final scheduleTz = tz.TZDateTime.from(scheduleAt, tz.local);

      await _plugin.zonedSchedule(
        id: _baseId + i,
        title: 'คิดถึงนะ กลับมาดูไพ่กัน',
        body: 'เปิดแอพรับคำทำนายใหม่ได้เลย',
        scheduledDate: scheduleTz,
        notificationDetails: const NotificationDetails(
          android: _androidDetails,
          iOS: _darwinDetails,
          macOS: _darwinDetails,
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
