import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // ✅ Initialize notifications properly
  Future<void> initializeNotifications() async {
    // Initialize for Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Initialize for iOS
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // ✅ Request permission for notifications (Android 13+)
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation?.requestNotificationsPermission();
  }

  // ✅ Check notification permission
  Future<bool> checkPermission() async {
    // For flutter_local_notifications, we assume permission is granted after requesting
    // You can implement more sophisticated permission checking if needed
    return true;
  }

  // ✅ Send BSE reminder notification instantly
  Future<void> sendInstantNotification() async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'bse_reminder_channel',
      'BSE Reminder Notifications',
      channelDescription: 'Notifications to remind about BSE checkups',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      1, // Unique ID
      '🔔 Pemeriksaan Kendiri BSE',
      'Anda telah mengaktifkan peringatan untuk pemeriksaan payudara bulanan!',
      platformChannelSpecifics,
    );

    print("🔔 Instant notification sent.");
  }

  // ✅ Cancel notification
  Future<void> cancelReminderNotification() async {
    await flutterLocalNotificationsPlugin.cancel(1);
    print("🛑 Reminder notification canceled.");
  }

  // ✅ Monitor Firestore changes to trigger notification
  void monitorReminderChanges() {
    User? user = _auth.currentUser;
    if (user != null) {
      _firestore.collection('users').doc(user.uid).snapshots().listen((doc) async {
        if (doc.exists) {
          bool currentReminderValue = doc.data()?['Reminder'] ?? false;

          // 🔔 Trigger notification only when switching ON
          if (currentReminderValue) {
            await sendInstantNotification();
          }
        }
      });
    }
  }
}
