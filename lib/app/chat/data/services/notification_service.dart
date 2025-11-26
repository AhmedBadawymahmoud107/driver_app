import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  /// تهيئة التنبيهات
  static Future<void> initialize() async {
    // تهيئة إعدادات التنبيهات المحلية
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(settings);

    // طلب إذن المستخدم لتلقي الإشعارات
    await _fcm.requestPermission();

    // الاستماع للرسائل أثناء فتح التطبيق
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      showLocalNotification(message);
    });
  }

  ///  عرض إشعار محلي عند وصول إشعار FCM
  static Future<void> showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'chat_channel',
      'Chat Notifications',
      channelDescription: 'Notifications for new chat messages',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails platformDetails =
    NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'New Message',
      message.notification?.body ?? 'You have a new message',
      platformDetails,
    );
  }

  ///  الحصول على FCM Token
  static Future<String?> getDeviceToken() async {
    return await _fcm.getToken();
  }

  /// إرسال إشعار يدوي (مثلاً عند إرسال رسالة جديدة)
  static Future<void> sendPushNotification({
    required String token,
    required String title,
    required String body,
  }) async {
    const String serverKey = 'YOUR_FCM_SERVER_KEY_HERE'; // ضيف الـ server key هنا

    try {
      await http.post(
        Uri.parse('https://fcm.googleapis.com/fcm/send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'key=$serverKey',
        },
        body: jsonEncode({
          'to': token,
          'notification': {
            'title': title,
            'body': body,
            'sound': 'default',
          },
        }),
      );
    } catch (e) {
      print('Error sending push notification: $e');
    }
  }
}
