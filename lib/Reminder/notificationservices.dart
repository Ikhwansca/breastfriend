import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  NotificationService() {
    initializeNotifications();
  }

  /// ✅ Initialize notifications for Android & iOS
  Future<void> initializeNotifications() async {
    // Android settings
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings (Request permissions)
    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings settings =
    InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _flutterLocalNotificationsPlugin.initialize(settings);

    // ✅ Request iOS permissions
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// ✅ Send an **instant notification**
  Future<void> sendReminderNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'bse_instant_channel',
      'BSE Reminder',
      channelDescription: 'Reminder for monthly breast self-examination',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      1, // Notification ID
      'Peringatan BSE',
      'Jangan lupa lakukan pemeriksaan kendiri bulan ini!',
      details,
    );

    print("✅ Instant reminder notification sent.");
  }

  /// ❌ Cancel any active notifications
  Future<void> cancelReminderNotification() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
    print("❌ Reminder notification canceled.");
  }
}
