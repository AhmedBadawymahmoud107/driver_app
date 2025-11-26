import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

enum NotificationCategory {
  general,
  emergency,
  load,
  system,
  bid,
  trip,
}

class NotificationController extends GetxController {
  late FlutterLocalNotificationsPlugin _notificationsPlugin;
  var unreadCount = 0.obs;
  var notifications = <NotificationModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    _notificationsPlugin = FlutterLocalNotificationsPlugin();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }

    final iosPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    required NotificationCategory category,
    String? payload,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'freight_transport_channel',
        'Freight Transport Notifications',
        channelDescription: 'Notifications for freight transport app',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      await _notificationsPlugin.show(
        id,
        title,
        body,
        notificationDetails,
        payload: payload,
      );

      // Add to local notifications list
      _addNotificationToList(
        NotificationModel(
          id: id.toString(),
          title: title,
          body: body,
          category: category,
          timestamp: DateTime.now(),
          isRead: false,
        ),
      );

      print('NotificationController: Notification sent - $title');
    } catch (e) {
      print('NotificationController: Error showing notification: $e');
    }
  }

  void _addNotificationToList(NotificationModel notification) {
    notifications.insert(0, notification);
    if (!notification.isRead) {
      unreadCount.value++;
    }

    // Keep only last 50 notifications
    if (notifications.length > 50) {
      notifications.removeRange(50, notifications.length);
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    print('NotificationController: Notification tapped with payload: ${response.payload}');

    // Handle notification tap based on payload
    if (response.payload != null) {
      _handleNotificationAction(response.payload!);
    }
  }

  void _handleNotificationAction(String payload) {
    try {
      // Parse payload and navigate accordingly
      final parts = payload.split('|');
      if (parts.length >= 2) {
        final type = parts[0];
        final data = parts[1];

        switch (type) {
          case 'load':
            Get.toNamed('/load-details', arguments: {'loadId': data});
            break;
          case 'bid':
            Get.toNamed('/bid-details', arguments: {'bidId': data});
            break;
          case 'trip':
            Get.toNamed('/trip-details', arguments: {'tripId': data});
            break;
          default:
            Get.toNamed('/notifications');
        }
      }
    } catch (e) {
      print('NotificationController: Error handling notification action: $e');
    }
  }

  void markAsRead(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !notifications[index].isRead) {
      notifications[index] = notifications[index].copyWith(isRead: true);
      unreadCount.value--;
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < notifications.length; i++) {
      if (!notifications[i].isRead) {
        notifications[i] = notifications[i].copyWith(isRead: true);
      }
    }
    unreadCount.value = 0;
  }

  void clearNotification(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      if (!notifications[index].isRead) {
        unreadCount.value--;
      }
      notifications.removeAt(index);
    }
  }

  void clearAllNotifications() {
    notifications.clear();
    unreadCount.value = 0;
  }

  // Predefined notification methods for common scenarios
  Future<void> showLoadNotification({
    required String loadTitle,
    required String loadId,
    required double budget,
  }) async {
    await showLocalNotification(
      title: 'شحنة جديدة متاحة',
      body: '$loadTitle - الميزانية: $budget ريال',
      category: NotificationCategory.load,
      payload: 'load|$loadId',
    );
  }

  Future<void> showBidAcceptedNotification({
    required String loadTitle,
    required String bidId,
  }) async {
    await showLocalNotification(
      title: 'تم قبول عرضك',
      body: 'تم قبول عرضك للشحنة: $loadTitle',
      category: NotificationCategory.bid,
      payload: 'bid|$bidId',
    );
  }

  Future<void> showBidRejectedNotification({
    required String loadTitle,
  }) async {
    await showLocalNotification(
      title: 'تم رفض عرضك',
      body: 'تم رفض عرضك للشحنة: $loadTitle',
      category: NotificationCategory.bid,
    );
  }

  Future<void> showTripStartedNotification({
    required String tripId,
    required String destination,
  }) async {
    await showLocalNotification(
      title: 'بدأت الرحلة',
      body: 'بدأت رحلتك إلى $destination',
      category: NotificationCategory.trip,
      payload: 'trip|$tripId',
    );
  }

  Future<void> showEmergencyNotification({
    required String message,
  }) async {
    await showLocalNotification(
      title: 'تنبيه طوارئ',
      body: message,
      category: NotificationCategory.emergency,
    );
  }

  // Get notifications by category
  List<NotificationModel> getNotificationsByCategory(NotificationCategory category) {
    return notifications.where((n) => n.category == category).toList();
  }

  // Get unread notifications
  List<NotificationModel> get unreadNotifications {
    return notifications.where((n) => !n.isRead).toList();
  }
}

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final DateTime timestamp;
  final bool isRead;
  final String? payload;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timestamp,
    this.isRead = false,
    this.payload,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    NotificationCategory? category,
    DateTime? timestamp,
    bool? isRead,
    String? payload,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      payload: payload ?? this.payload,
    );
  }

  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} دقيقة';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} ساعة';
    } else {
      return '${difference.inDays} يوم';
    }
  }

  IconData get categoryIcon {
    switch (category) {
      case NotificationCategory.general:
        return Icons.info_outline;
      case NotificationCategory.emergency:
        return Icons.warning;
      case NotificationCategory.load:
        return Icons.local_shipping;
      case NotificationCategory.system:
        return Icons.settings;
      case NotificationCategory.bid:
        return Icons.gavel;
      case NotificationCategory.trip:
        return Icons.route;
    }
  }

  Color get categoryColor {
    switch (category) {
      case NotificationCategory.general:
        return Colors.blue;
      case NotificationCategory.emergency:
        return Colors.red;
      case NotificationCategory.load:
        return Colors.green;
      case NotificationCategory.system:
        return Colors.grey;
      case NotificationCategory.bid:
        return Colors.orange;
      case NotificationCategory.trip:
        return Colors.purple;
    }
  }
}

extension NotificationCategoryExtension on NotificationCategory {
  String get displayName {
    switch (this) {
      case NotificationCategory.general:
        return 'عام';
      case NotificationCategory.emergency:
        return 'طوارئ';
      case NotificationCategory.load:
        return 'شحنات';
      case NotificationCategory.system:
        return 'نظام';
      case NotificationCategory.bid:
        return 'عروض';
      case NotificationCategory.trip:
        return 'رحلات';
    }
  }
}