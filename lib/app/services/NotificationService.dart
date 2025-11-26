// notification_service.dart
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:io';

class NotificationService {
  static const String _channelKey = 'freight_driver_channel';
  static const String _loadNotificationChannelKey = 'load_notifications';
  static const String _bidNotificationChannelKey = 'bid_notifications';
  static const String _generalChannelKey = 'general_notifications';
  static const String _urgentChannelKey = 'urgent_notifications';

  // Notification IDs
  static const int _newLoadNotificationId = 1001;
  static const int _bidAcceptedNotificationId = 1002;
  static const int _bidRejectedNotificationId = 1003;
  static const int _loadAssignedNotificationId = 1004;
  static const int _generalNotificationId = 1005;
  static const int _urgentNotificationId = 1006;

  static FirebaseMessaging? _firebaseMessaging;

  /// Initialize the notification service
  static Future<void> initialize() async {
    try {
      // Initialize Awesome Notifications
      await AwesomeNotifications().initialize(
        'resource://drawable/ic_notification', // Default app icon
        [
          // General notification channel
          NotificationChannel(
            channelKey: _generalChannelKey,
            channelName: 'General Notifications',
            channelDescription: 'General app notifications',
            defaultColor: Colors.blue,
            ledColor: Colors.white,
            importance: NotificationImportance.Default,
            channelShowBadge: true,
            onlyAlertOnce: false,
            playSound: true,
            criticalAlerts: false,
          ),

          // Load notifications channel
          NotificationChannel(
            channelKey: _loadNotificationChannelKey,
            channelName: 'New Loads',
            channelDescription: 'Notifications for new available loads',
            defaultColor: Colors.green,
            ledColor: Colors.green,
            importance: NotificationImportance.High,
            channelShowBadge: true,
            onlyAlertOnce: false,
            playSound: true,
            soundSource: 'resource://raw/new_load_sound',
            criticalAlerts: false,
            defaultRingtoneType: DefaultRingtoneType.Notification,
          ),

          // Bid notifications channel
          NotificationChannel(
            channelKey: _bidNotificationChannelKey,
            channelName: 'Bid Updates',
            channelDescription: 'Notifications for bid status updates',
            defaultColor: Colors.orange,
            ledColor: Colors.orange,
            importance: NotificationImportance.High,
            channelShowBadge: true,
            onlyAlertOnce: false,
            playSound: true,
            soundSource: 'resource://raw/bid_update_sound',
            criticalAlerts: false,
          ),

          // Urgent notifications channel
          NotificationChannel(
            channelKey: _urgentChannelKey,
            channelName: 'Urgent Notifications',
            channelDescription: 'Critical and urgent notifications',
            defaultColor: Colors.red,
            ledColor: Colors.red,
            importance: NotificationImportance.Max,
            channelShowBadge: true,
            onlyAlertOnce: false,
            playSound: true,
            soundSource: 'resource://raw/urgent_sound',
            criticalAlerts: true,
            defaultRingtoneType: DefaultRingtoneType.Alarm,
          ),
        ],
        debug: false,
      );

      // Set up notification action listeners
      _setupNotificationListeners();

      // Initialize Firebase Messaging
      await _initializeFirebaseMessaging();

      // Request notification permissions
      await requestNotificationPermissions();

      print('NotificationService: Initialized successfully');
    } catch (e) {
      print('NotificationService: Initialization error: $e');
      rethrow;
    }
  }

  /// Request notification permissions from the user
  static Future<bool> requestNotificationPermissions() async {
    try {
      bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
      if (!isAllowed) {
        isAllowed = await AwesomeNotifications().requestPermissionToSendNotifications();
      }

      // Request precise alarm permission for urgent notifications (Android 12+)
      if (Platform.isAndroid) {
        await AwesomeNotifications().requestPermissionToSendNotifications(
          channelKey: _urgentChannelKey,
          permissions: [
            NotificationPermission.Alert,
            NotificationPermission.Sound,
            NotificationPermission.Badge,
            NotificationPermission.Vibration,
            NotificationPermission.Light,
            NotificationPermission.CriticalAlert,
            NotificationPermission.OverrideDnD,
            NotificationPermission.PreciseAlarms,
            NotificationPermission.FullScreenIntent,
          ],
        );
      }

      return isAllowed;
    } catch (e) {
      print('NotificationService: Permission request error: $e');
      return false;
    }
  }

  /// Initialize Firebase Messaging for push notifications
  static Future<void> _initializeFirebaseMessaging() async {
    try {
      _firebaseMessaging = FirebaseMessaging.instance;

      // Request permission for iOS
      NotificationSettings settings = await _firebaseMessaging!.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: true,
        provisional: false,
        sound: true,
      );

      print('NotificationService: Firebase permission status: ${settings.authorizationStatus}');

      // Handle background messages
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification taps when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Handle initial message when app is opened from notification
      RemoteMessage? initialMessage = await _firebaseMessaging!.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }

      // Get FCM token
      String? token = await _firebaseMessaging!.getToken();
      print('NotificationService: FCM Token: $token');

      // Listen to token refresh
      _firebaseMessaging!.onTokenRefresh.listen((newToken) {
        print('NotificationService: FCM Token refreshed: $newToken');
        // TODO: Send new token to your backend
        _updateTokenOnServer(newToken);
      });

    } catch (e) {
      print('NotificationService: Firebase Messaging initialization error: $e');
    }
  }

  /// Set up notification action listeners
  static void _setupNotificationListeners() {
    // Listen to notification actions
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceivedMethod,
      onNotificationCreatedMethod: _onNotificationCreatedMethod,
      onNotificationDisplayedMethod: _onNotificationDisplayedMethod,
      onDismissActionReceivedMethod: _onDismissActionReceivedMethod,
    );
  }

  /// Handle notification actions
  static Future<void> _onActionReceivedMethod(ReceivedAction receivedAction) async {
    try {
      print('NotificationService: Action received: ${receivedAction.actionType}');

      final payload = receivedAction.payload;
      final actionType = receivedAction.actionType;

      switch (actionType) {
        case ActionType.Default:
          _handleNotificationTapFromPayload(payload);
          break;
        case ActionType.SilentAction:
        // Handle silent actions
          break;
        case ActionType.SilentBackgroundAction:
        // Handle background actions
          break;
        case ActionType.KeepOnTop:
        // Handle keep on top actions
          break;
        case ActionType.DisabledAction:
        // Handle disabled actions
          break;
        case ActionType.DismissAction:
        // Handle dismiss actions
          break;
        case ActionType.InputField:
        // Handle input field actions
          final inputText = receivedAction.buttonKeyInput;
          print('NotificationService: Input received: $inputText');
          break;
        case null:
          // TODO: Handle this case.
          throw UnimplementedError();
      }
    } catch (e) {
      print('NotificationService: Action received error: $e');
    }
  }

  static Future<void> _onNotificationCreatedMethod(ReceivedNotification receivedNotification) async {
    print('NotificationService: Notification created: ${receivedNotification.id}');
  }

  static Future<void> _onNotificationDisplayedMethod(ReceivedNotification receivedNotification) async {
    print('NotificationService: Notification displayed: ${receivedNotification.id}');
  }

  static Future<void> _onDismissActionReceivedMethod(ReceivedAction receivedAction) async {
    print('NotificationService: Notification dismissed: ${receivedAction.id}');
  }

  /// Handle foreground Firebase messages
  static void _handleForegroundMessage(RemoteMessage message) {
    print('NotificationService: Foreground message received: ${message.messageId}');

    // Show local notification for foreground messages
    if (message.notification != null) {
      showFirebaseNotification(
        title: message.notification!.title ?? 'New Notification',
        body: message.notification!.body ?? '',
        payload: message.data,
      );
    }
  }

  /// Handle notification tap navigation
  static void _handleNotificationTap(RemoteMessage message) {
    print('NotificationService: Notification tapped: ${message.messageId}');
    _handleNotificationTapFromPayload(
      message.data.map((key, value) => MapEntry(key, value?.toString())),
    );
  }


  /// Handle notification tap with payload
  static void _handleNotificationTapFromPayload(Map<String, String?>? payload) {
    if (payload == null) return;

    try {
      final type = payload['type'];
      final id = payload['id'];

      switch (type) {
        case 'new_load':
          if (id != null) {
            Get.toNamed('/load-details', arguments: {'loadId': id});
          } else {
            Get.toNamed('/available-loads');
          }
          break;
        case 'bid_accepted':
        case 'bid_rejected':
          if (id != null) {
            Get.toNamed('/my-bids', arguments: {'bidId': id});
          } else {
            Get.toNamed('/my-bids');
          }
          break;
        case 'load_assigned':
          if (id != null) {
            Get.toNamed('/shipment-details', arguments: {'shipmentId': id});
          } else {
            Get.toNamed('/shipments');
          }
          break;
        case 'general':
          Get.toNamed('/notifications');
          break;
        case 'earnings':
          Get.toNamed('/earnings');
          break;
        case 'profile_verification':
          Get.toNamed('/profile');
          break;
        case 'support':
          Get.toNamed('/support');
          break;
        default:
          Get.toNamed('/home');
      }
    } catch (e) {
      print('NotificationService: Navigation error: $e');
      Get.toNamed('/home');
    }
  }

  /// Firebase background message handler
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    print('NotificationService: Background message received: ${message.messageId}');

    // Handle background message processing
    if (message.data.isNotEmpty) {
      // Process the data payload
      await _processBackgroundNotification(message.data);
    }
  }

  /// Process background notifications
  static Future<void> _processBackgroundNotification(Map<String, dynamic> data) async {
    try {
      final type = data['type'];

      switch (type) {
        case 'new_load':
        // Update local data or trigger sync
          print('NotificationService: Processing new load notification in background');
          break;
        case 'bid_update':
        // Update bid status locally
          print('NotificationService: Processing bid update notification in background');
          break;
        default:
          print('NotificationService: Processing general notification in background');
      }
    } catch (e) {
      print('NotificationService: Background processing error: $e');
    }
  }

  /// Show a new load notification
  static Future<void> showNewLoadNotification({
    required String loadId,
    required String title,
    required String location,
    required double budget,
    required String vehicleType,
    bool isUrgent = false,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _newLoadNotificationId + loadId.hashCode,
          channelKey: isUrgent ? _urgentChannelKey : _loadNotificationChannelKey,
          title: isUrgent ? '🚨 URGENT LOAD' : '📦 New Load Available',
          body: '$title\n📍 $location\n💰 ₹${budget.toStringAsFixed(0)}\n🚛 $vehicleType',
          summary: 'New load in $location',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_load',
          bigPicture: 'resource://drawable/bg_load_notification',
          payload: {
            'type': 'new_load',
            'id': loadId,
            'location': location,
            'budget': budget.toString(),
            'vehicleType': vehicleType,
          },
          category: NotificationCategory.Recommendation,
          criticalAlert: isUrgent,
          wakeUpScreen: isUrgent,
          fullScreenIntent: isUrgent,
          autoDismissible: !isUrgent,
          locked: isUrgent,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'view_load',
            label: 'View Details',
            actionType: ActionType.Default,
            isDangerousOption: false,
          ),
          NotificationActionButton(
            key: 'dismiss',
            label: 'Dismiss',
            actionType: ActionType.DismissAction,
            isDangerousOption: false,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing new load notification: $e');
    }
  }

  /// Show bid accepted notification
  static Future<void> showBidAcceptedNotification({
    required String bidId,
    required String loadTitle,
    required double bidAmount,
    required String pickupLocation,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _bidAcceptedNotificationId + bidId.hashCode,
          channelKey: _bidNotificationChannelKey,
          title: '🎉 Bid Accepted!',
          body: 'Your bid of ₹${bidAmount.toStringAsFixed(0)} for "$loadTitle" has been accepted!\n📍 Pickup: $pickupLocation',
          summary: 'Bid accepted for $loadTitle',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_bid_accepted',
          payload: {
            'type': 'bid_accepted',
            'id': bidId,
            'loadTitle': loadTitle,
            'bidAmount': bidAmount.toString(),
          },
          category: NotificationCategory.Status,
          criticalAlert: false,
          wakeUpScreen: true,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'view_shipment',
            label: 'View Shipment',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing bid accepted notification: $e');
    }
  }

  /// Show bid rejected notification
  static Future<void> showBidRejectedNotification({
    required String bidId,
    required String loadTitle,
    required double bidAmount,
    String? reason,
  }) async {
    try {
      String body = 'Your bid of ₹${bidAmount.toStringAsFixed(0)} for "$loadTitle" was not selected.';
      if (reason != null && reason.isNotEmpty) {
        body += '\nReason: $reason';
      }
      body += '\nDon\'t give up! More opportunities await.';

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _bidRejectedNotificationId + bidId.hashCode,
          channelKey: _bidNotificationChannelKey,
          title: '📋 Bid Update',
          body: body,
          summary: 'Bid update for $loadTitle',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_bid_rejected',
          payload: {
            'type': 'bid_rejected',
            'id': bidId,
            'loadTitle': loadTitle,
            'bidAmount': bidAmount.toString(),
          },
          category: NotificationCategory.Status,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'find_more_loads',
            label: 'Find More Loads',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing bid rejected notification: $e');
    }
  }

  /// Show load assigned notification
  static Future<void> showLoadAssignedNotification({
    required String shipmentId,
    required String loadTitle,
    required String pickupLocation,
    required DateTime pickupTime,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _loadAssignedNotificationId + shipmentId.hashCode,
          channelKey: _bidNotificationChannelKey,
          title: '🚛 Load Assigned',
          body: 'Load "$loadTitle" has been assigned to you!\n📍 Pickup: $pickupLocation\n⏰ ${_formatDateTime(pickupTime)}',
          summary: 'New shipment assigned',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_shipment',
          payload: {
            'type': 'load_assigned',
            'id': shipmentId,
            'loadTitle': loadTitle,
          },
          category: NotificationCategory.Transport,
          wakeUpScreen: true,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'view_details',
            label: 'View Details',
            actionType: ActionType.Default,
          ),
          NotificationActionButton(
            key: 'start_navigation',
            label: 'Navigate',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing load assigned notification: $e');
    }
  }

  /// Show general notification
  static Future<void> showGeneralNotification({
    required String title,
    required String body,
    String? summary,
    Map<String, String?>? payload,
    List<NotificationActionButton>? actionButtons,
    NotificationLayout layout = NotificationLayout.Default,
    String? largeIcon,
    String? bigPicture,
    NotificationCategory category = NotificationCategory.Message,
    bool criticalAlert = false,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _generalNotificationId + DateTime.now().millisecondsSinceEpoch,
          channelKey: criticalAlert ? _urgentChannelKey : _generalChannelKey,
          title: title,
          body: body,
          summary: summary,
          notificationLayout: layout,
          largeIcon: largeIcon,
          bigPicture: bigPicture,
          payload: payload ?? {'type': 'general'},
          category: category,
          criticalAlert: criticalAlert,
          wakeUpScreen: criticalAlert,
        ),
        actionButtons: actionButtons,
      );
    } catch (e) {
      print('NotificationService: Error showing general notification: $e');
    }
  }

  /// Show earnings notification
  static Future<void> showEarningsNotification({
    required double amount,
    required String loadTitle,
    required String period,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _generalNotificationId + DateTime.now().millisecondsSinceEpoch,
          channelKey: _generalChannelKey,
          title: '💰 Payment Received',
          body: 'You earned ${amount.toStringAsFixed(0)} دينار for "$loadTitle"\nPeriod: $period',
          summary: 'New earnings credited',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_earnings',
          payload: {
            'type': 'earnings',
            'amount': amount.toString(),
            'period': period,
          },
          category: NotificationCategory.Status,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'view_earnings',
            label: 'View Earnings',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing earnings notification: $e');
    }
  }

  /// Show document verified notification
  static Future<void> showDocumentVerifiedNotification({
    required String documentType,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _generalNotificationId + DateTime.now().millisecondsSinceEpoch,
          channelKey: _generalChannelKey,
          title: '✅ Document Verified',
          body: 'Your $documentType has been successfully verified and approved.',
          summary: 'Document verification complete',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_document_verified',
          payload: {
            'type': 'document_verified',
            'documentType': documentType,
          },
          category: NotificationCategory.Status,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'view_documents',
            label: 'View Documents',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing document verified notification: $e');
    }
  }

  /// Show document rejected notification
  static Future<void> showDocumentRejectedNotification({
    required String documentType,
    String? reason,
  }) async {
    try {
      String body = 'Your $documentType submission needs attention.';
      if (reason != null && reason.isNotEmpty) {
        body += '\nReason: $reason';
      }
      body += '\nPlease upload a corrected version.';

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _generalNotificationId + DateTime.now().millisecondsSinceEpoch,
          channelKey: _generalChannelKey,
          title: '⚠️ Document Needs Revision',
          body: body,
          summary: 'Document revision required',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_document_rejected',
          payload: {
            'type': 'document_rejected',
            'documentType': documentType,
            'reason': reason ?? '',
          },
          category: NotificationCategory.Status,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'view_documents',
            label: 'Fix Documents',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing document rejected notification: $e');
    }
  }

  /// Show payment received notification
  static Future<void> showPaymentReceivedNotification({
    required double amount,
    required String loadTitle,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _generalNotificationId + DateTime.now().millisecondsSinceEpoch,
          channelKey: _generalChannelKey,
          title: '💰 Payment Received',
          body: 'Payment of ${amount.toStringAsFixed(0)} دينار received for "$loadTitle"',
          summary: 'New payment credited',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_payment',
          payload: {
            'type': 'payment_received',
            'amount': amount.toString(),
            'loadTitle': loadTitle,
          },
          category: NotificationCategory.Status,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'view_earnings',
            label: 'View Earnings',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing payment received notification: $e');
    }
  }

  /// Show delivery reminder notification
  static Future<void> showDeliveryReminderNotification({
    required String loadTitle,
    required String deliveryLocation,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _generalNotificationId + DateTime.now().millisecondsSinceEpoch,
          channelKey: _urgentChannelKey,
          title: '🚛 Delivery Reminder',
          body: 'Delivery scheduled for "$loadTitle"\nLocation: $deliveryLocation',
          summary: 'Upcoming delivery',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_delivery_reminder',
          payload: {
            'type': 'delivery_reminder',
            'loadTitle': loadTitle,
            'deliveryLocation': deliveryLocation,
          },
          category: NotificationCategory.Transport,
          criticalAlert: true,
          wakeUpScreen: true,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'start_delivery',
            label: 'Start Delivery',
            actionType: ActionType.Default,
          ),
          NotificationActionButton(
            key: 'navigate',
            label: 'Navigate',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing delivery reminder notification: $e');
    }
  }

  /// Show maintenance reminder notification
  static Future<void> showMaintenanceReminderNotification({
    required String vehicleNumber,
    required String documentType,
    required int daysLeft,
  }) async {
    try {
      String urgencyLevel = daysLeft <= 7 ? '🚨 URGENT' : '⚠️ REMINDER';

      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: _generalNotificationId + DateTime.now().millisecondsSinceEpoch,
          channelKey: daysLeft <= 7 ? _urgentChannelKey : _generalChannelKey,
          title: '$urgencyLevel Maintenance Due',
          body: 'Vehicle $vehicleNumber\n$documentType expires in $daysLeft days\nRenew now to avoid service interruption.',
          summary: 'Maintenance reminder',
          notificationLayout: NotificationLayout.BigText,
          largeIcon: 'resource://drawable/ic_maintenance',
          payload: {
            'type': 'maintenance_reminder',
            'vehicleNumber': vehicleNumber,
            'documentType': documentType,
            'daysLeft': daysLeft.toString(),
          },
          category: NotificationCategory.Status,
          criticalAlert: daysLeft <= 7,
          wakeUpScreen: daysLeft <= 7,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'view_vehicle',
            label: 'View Vehicle',
            actionType: ActionType.Default,
          ),
          NotificationActionButton(
            key: 'renew_document',
            label: 'Renew Now',
            actionType: ActionType.Default,
          ),
        ],
      );
    } catch (e) {
      print('NotificationService: Error showing maintenance reminder notification: $e');
    }
  }

  /// Show Firebase push notification as local notification
  static Future<void> showFirebaseNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payload,
    String? imageUrl,
  }) async {
    try {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch,
          channelKey: _generalChannelKey,
          title: title,
          body: body,
          notificationLayout: imageUrl != null
              ? NotificationLayout.BigPicture
              : NotificationLayout.BigText,
          bigPicture: imageUrl,
          payload: payload?.map((key, value) => MapEntry(key, value.toString())),
          category: NotificationCategory.Message,
        ),
      );
    } catch (e) {
      print('NotificationService: Error showing Firebase notification: $e');
    }
  }

  /// Cancel a specific notification
  static Future<void> cancelNotification(int id) async {
    try {
      await AwesomeNotifications().cancel(id);
    } catch (e) {
      print('NotificationService: Error canceling notification: $e');
    }
  }

  /// Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    try {
      await AwesomeNotifications().cancelAll();
    } catch (e) {
      print('NotificationService: Error canceling all notifications: $e');
    }
  }

  /// Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    try {
      return await AwesomeNotifications().isNotificationAllowed();
    } catch (e) {
      print('NotificationService: Error checking notification permission: $e');
      return false;
    }
  }

  /// Get notification settings
  static Future<void> openNotificationSettings() async {
    try {
      await AwesomeNotifications().showNotificationConfigPage();
    } catch (e) {
      print('NotificationService: Error opening notification settings: $e');
    }
  }

  /// Update FCM token on server
  static Future<void> _updateTokenOnServer(String token) async {
    try {
      // TODO: Implement API call to update token on your backend
      print('NotificationService: Updating token on server: $token');

      // Example implementation:
      // await ApiService.updateFcmToken(token);
    } catch (e) {
      print('NotificationService: Error updating token on server: $e');
    }
  }

  /// Get FCM token
  static Future<String?> getFCMToken() async {
    try {
      return await _firebaseMessaging?.getToken();
    } catch (e) {
      print('NotificationService: Error getting FCM token: $e');
      return null;
    }
  }

  /// Subscribe to topic
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging?.subscribeToTopic(topic);
      print('NotificationService: Subscribed to topic: $topic');
    } catch (e) {
      print('NotificationService: Error subscribing to topic: $e');
    }
  }

  /// Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging?.unsubscribeFromTopic(topic);
      print('NotificationService: Unsubscribed from topic: $topic');
    } catch (e) {
      print('NotificationService: Error unsubscribing from topic: $e');
    }
  }

  /// Format DateTime for display
  static String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ${difference.inHours % 24}h';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ${difference.inMinutes % 60}m';
    } else {
      return '${difference.inMinutes}m';
    }
  }

  /// Dispose resources
  static Future<void> dispose() async {
    try {
      await AwesomeNotifications().dispose();
      print('NotificationService: Disposed successfully');
    } catch (e) {
      print('NotificationService: Dispose error: $e');
    }
  }
}