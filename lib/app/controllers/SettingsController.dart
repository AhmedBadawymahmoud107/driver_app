import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../controllers/AuthController.dart';
import '../models/DriverActivityModel.dart';
import '../services/firestore_service.dart';

class SettingsController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();
  final GetStorage _storage = GetStorage();

  // Notification settings
  var newLoadsNotifications = true.obs;
  var bidStatusNotifications = true.obs;
  var tripNotifications = true.obs;
  var messageNotifications = true.obs;

  // App settings
  var selectedLanguage = 'ar'.obs;
  var selectedTheme = 'light'.obs;
  var selectedMapProvider = 'Google Maps'.obs;
  var offlineMode = false.obs;

  // Location settings
  var locationTracking = true.obs;
  var shareLocationWithCustomers = true.obs;
  var locationAccuracy = 'high'.obs;

  // Security settings
  var biometricAuth = false.obs;
  var autoLogin = true.obs;

  // Data settings
  var offlineDataSaving = true.obs;

  // App info
  var appVersion = '1.0.0'.obs;
  var lastUpdateDate = '2024-01-15'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  void _loadSettings() {
    try {
      // Load notification settings
      newLoadsNotifications.value = _storage.read('new_loads_notifications') ?? true;
      bidStatusNotifications.value = _storage.read('bid_status_notifications') ?? true;
      tripNotifications.value = _storage.read('trip_notifications') ?? true;
      messageNotifications.value = _storage.read('message_notifications') ?? true;

      // Load app settings
      selectedLanguage.value = _storage.read('selected_language') ?? 'ar';
      selectedTheme.value = _storage.read('selected_theme') ?? 'light';
      selectedMapProvider.value = _storage.read('selected_map_provider') ?? 'Google Maps';
      offlineMode.value = _storage.read('offline_mode') ?? false;

      // Load location settings
      locationTracking.value = _storage.read('location_tracking') ?? true;
      shareLocationWithCustomers.value = _storage.read('share_location_with_customers') ?? true;
      locationAccuracy.value = _storage.read('location_accuracy') ?? 'high';

      // Load security settings
      biometricAuth.value = _storage.read('biometric_auth') ?? false;
      autoLogin.value = _storage.read('auto_login') ?? true;

      // Load data settings
      offlineDataSaving.value = _storage.read('offline_data_saving') ?? true;

      print('SettingsController: Settings loaded successfully');
    } catch (e) {
      print('SettingsController: Error loading settings: $e');
    }
  }

  // Notification settings methods
  void setNewLoadsNotifications(bool value) {
    newLoadsNotifications.value = value;
    _storage.write('new_loads_notifications', value);
    _logSettingChange('new_loads_notifications', value);
  }

  void setBidStatusNotifications(bool value) {
    bidStatusNotifications.value = value;
    _storage.write('bid_status_notifications', value);
    _logSettingChange('bid_status_notifications', value);
  }

  void setTripNotifications(bool value) {
    tripNotifications.value = value;
    _storage.write('trip_notifications', value);
    _logSettingChange('trip_notifications', value);
  }

  void setMessageNotifications(bool value) {
    messageNotifications.value = value;
    _storage.write('message_notifications', value);
    _logSettingChange('message_notifications', value);
  }

  // App settings methods
  void setLanguage(String language) {
    selectedLanguage.value = language;
    _storage.write('selected_language', language);

    // Apply language change
    Get.updateLocale(Locale(language));

    _logSettingChange('language', language);
    _showSuccess('تم تغيير اللغة بنجاح');
  }

  void setTheme(String theme) {
    selectedTheme.value = theme;
    _storage.write('selected_theme', theme);

    // Apply theme change
    switch (theme) {
      case 'light':
        Get.changeThemeMode(ThemeMode.light);
        break;
      case 'dark':
        Get.changeThemeMode(ThemeMode.dark);
        break;
      case 'system':
        Get.changeThemeMode(ThemeMode.system);
        break;
    }

    _logSettingChange('theme', theme);
    _showSuccess('تم تغيير المظهر بنجاح');
  }

  void setMapProvider(String provider) {
    selectedMapProvider.value = provider;
    _storage.write('selected_map_provider', provider);
    _logSettingChange('map_provider', provider);
    _showSuccess('تم تغيير مزود الخرائط بنجاح');
  }

  void setOfflineMode(bool value) {
    offlineMode.value = value;
    _storage.write('offline_mode', value);
    _logSettingChange('offline_mode', value);

    if (value) {
      _showSuccess('تم تفعيل الوضع دون اتصال');
    } else {
      _showSuccess('تم إلغاء الوضع دون اتصال');
    }
  }

  // Location settings methods
  void setLocationTracking(bool value) {
    locationTracking.value = value;
    _storage.write('location_tracking', value);
    _logSettingChange('location_tracking', value);

    if (value) {
      _showSuccess('تم تفعيل تتبع الموقع');
    } else {
      _showSuccess('تم إلغاء تتبع الموقع');
    }
  }

  void setShareLocationWithCustomers(bool value) {
    shareLocationWithCustomers.value = value;
    _storage.write('share_location_with_customers', value);
    _logSettingChange('share_location_with_customers', value);
  }

  void setLocationAccuracy(String accuracy) {
    locationAccuracy.value = accuracy;
    _storage.write('location_accuracy', accuracy);
    _logSettingChange('location_accuracy', accuracy);
    _showSuccess('تم تحديث دقة الموقع');
  }

  // Security settings methods
  void setBiometricAuth(bool value) {
    biometricAuth.value = value;
    _storage.write('biometric_auth', value);
    _logSettingChange('biometric_auth', value);

    if (value) {
      _showSuccess('تم تفعيل المصادقة البيومترية');
    } else {
      _showSuccess('تم إلغاء المصادقة البيومترية');
    }
  }

  void setAutoLogin(bool value) {
    autoLogin.value = value;
    _storage.write('auto_login', value);
    _logSettingChange('auto_login', value);
  }

  // Data settings methods
  void setOfflineDataSaving(bool value) {
    offlineDataSaving.value = value;
    _storage.write('offline_data_saving', value);
    _logSettingChange('offline_data_saving', value);
  }

  Future<void> clearCache() async {
    try {
      // Clear app cache
      await _storage.remove('cached_driver_data');
      await _storage.remove('cached_loads_data');
      await _storage.remove('cached_bids_data');

      _logSettingChange('cache_cleared', true);
      _showSuccess('تم مسح البيانات المؤقتة بنجاح');
    } catch (e) {
      print('SettingsController: Error clearing cache: $e');
      _showError('فشل في مسح البيانات المؤقتة');
    }
  }

  Future<void> exportData() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Prepare export data
      final exportData = {
        'driver_info': driver.toMap(),
        'settings': _getAllSettings(),
        'export_date': DateTime.now().toIso8601String(),
        'app_version': appVersion.value,
      };

      // Log export activity
      await FirestoreService.logDriverActivity(
        driver.firebaseUid,
        ActivityType.profileUpdate,
        'تم تصدير البيانات الشخصية',
        metadata: {
          'export_type': 'user_data',
          'data_size': exportData.toString().length,
        },
      );

      print('Export data prepared: ${exportData.keys}');
      _showSuccess('تم تحضير البيانات للتصدير');
    } catch (e) {
      print('SettingsController: Error exporting data: $e');
      _showError('فشل في تصدير البيانات');
    }
  }

  Future<void> checkForUpdates() async {
    try {
      // Simulate update check
      await Future.delayed(const Duration(seconds: 2));

      // In a real app, you would check with your server or app store
      final hasUpdate = false; // Simulated result

      if (hasUpdate) {
        Get.dialog(
          AlertDialog(
            title: const Text('تحديث متاح', textDirection: TextDirection.rtl),
            content: const Text(
              'يتوفر إصدار جديد من التطبيق. هل تريد تحديثه الآن؟',
              textDirection: TextDirection.rtl,
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('لاحقاً', textDirection: TextDirection.rtl),
              ),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  // Open app store or download update
                },
                child: const Text('تحديث', textDirection: TextDirection.rtl),
              ),
            ],
          ),
        );
      } else {
        _showSuccess('التطبيق محدث بآخر إصدار');
      }
    } catch (e) {
      print('SettingsController: Error checking for updates: $e');
      _showError('فشل في التحقق من التحديثات');
    }
  }

  Future<void> deleteAccount() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Show final confirmation
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('تأكيد حذف الحساب', textDirection: TextDirection.rtl),
          content: const Text(
            'هذا الإجراء لا يمكن التراجع عنه. سيتم حذف:\n\n'
                '• جميع بياناتك الشخصية\n'
                '• سجل الرحلات والأرباح\n'
                '• المستندات المرفوعة\n'
                '• إعدادات التطبيق\n\n'
                'اكتب "حذف" للتأكيد:',
            textDirection: TextDirection.rtl,
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('إلغاء', textDirection: TextDirection.rtl),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف نهائياً', textDirection: TextDirection.rtl),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        // Delete account from Firebase
        final success = await FirestoreService.deleteDriverAccount(driver.firebaseUid);

        if (success) {
          // Clear local storage
          await _storage.erase();

          // Logout and redirect to login
          await _authController.logout();

          _showSuccess('تم حذف الحساب بنجاح');
        } else {
          _showError('فشل في حذف الحساب. يرجى التواصل مع الدعم');
        }
      }
    } catch (e) {
      print('SettingsController: Error deleting account: $e');
      _showError('فشل في حذف الحساب. يرجى المحاولة مرة أخرى');
    }
  }

  Map<String, dynamic> _getAllSettings() {
    return {
      'notifications': {
        'new_loads': newLoadsNotifications.value,
        'bid_status': bidStatusNotifications.value,
        'trips': tripNotifications.value,
        'messages': messageNotifications.value,
      },
      'app': {
        'language': selectedLanguage.value,
        'theme': selectedTheme.value,
        'map_provider': selectedMapProvider.value,
        'offline_mode': offlineMode.value,
      },
      'location': {
        'tracking': locationTracking.value,
        'share_with_customers': shareLocationWithCustomers.value,
        'accuracy': locationAccuracy.value,
      },
      'security': {
        'biometric_auth': biometricAuth.value,
        'auto_login': autoLogin.value,
      },
      'data': {
        'offline_saving': offlineDataSaving.value,
      },
    };
  }

  void _logSettingChange(String setting, dynamic value) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم تغيير إعداد التطبيق: $setting',
          metadata: {
            'setting_name': setting,
            'new_value': value.toString(),
          },
        );
      }
    } catch (e) {
      print('SettingsController: Error logging setting change: $e');
    }
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'نجح',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[800],
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.error, color: Colors.red),
    );
  }

  @override
  void onClose() {
    super.onClose();
  }
}