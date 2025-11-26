import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../controllers/AuthController.dart';
import '../controllers/AvailableLoadsController.dart';
import '../controllers/MyBidsController.dart';
import '../controllers/ShipmentsController.dart';
import '../models/DriverActivityModel.dart';
import '../models/driver_model.dart';
import '../services/firestore_service.dart';

class NavigationItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const NavigationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

class MainController extends GetxController with GetTickerProviderStateMixin {
  final AuthController _authController = Get.find<AuthController>();

  // Observable variables
  var selectedIndex = 0.obs;
  var isLoading = false.obs;
  var isRefreshing = false.obs;

  // إضافة متغير للتحكم في حالة التوفر مع loading state
  var isToggling = false.obs;

  // For compatibility with different MainView implementations
  RxInt get currentIndex => selectedIndex;

  // Navigation items
  final List<NavigationItem> navigationItems = const [
    NavigationItem(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
    ),
    NavigationItem(
      label: 'الشحنات',
      icon: Icons.local_shipping_outlined,
      activeIcon: Icons.local_shipping,
    ),
    NavigationItem(
      label: 'عروضي',
      icon: Icons.gavel_outlined,
      activeIcon: Icons.gavel,
    ),
    NavigationItem(
      label: 'رحلاتي',
      icon: Icons.route_outlined,
      activeIcon: Icons.route,
    ),
    NavigationItem(
      label: 'الملف الشخصي',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
    ),
  ];

  // Tab controllers for sub-controllers
  late AvailableLoadsController loadsController;
  late MyBidsController bidsController;
  late ShipmentsController shipmentsController;

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
    _setupPeriodicUpdates();
    _logAppUsage();
  }

  void _initializeControllers() {
    try {
      // Initialize all tab controllers
      loadsController = Get.put(AvailableLoadsController(), permanent: true);
      bidsController = Get.put(MyBidsController(), permanent: true);
      shipmentsController = Get.put(ShipmentsController(), permanent: true);

      print('MainController: All tab controllers initialized');
    } catch (e) {
      print('MainController: Error initializing controllers: $e');
    }
  }

  void _setupPeriodicUpdates() {
    // Refresh data every 5 minutes when app is active
    ever(selectedIndex, (index) {
      _refreshCurrentTabData();
    });
  }

  void _logAppUsage() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.appOpen,
          'تم فتح التطبيق الرئيسي',
          metadata: {
            'platform': GetPlatform.isAndroid ? 'Android' : 'iOS',
            'timestamp': DateTime.now().toIso8601String(),
          },
        );
      }
    } catch (e) {
      print('MainController: Error logging app usage: $e');
    }
  }

  void changeTab(int index) {
    if (index < 0 || index > 4) return;

    selectedIndex.value = index;
    _logTabChange(index);
    _refreshCurrentTabData();
  }

  void _logTabChange(int index) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        // Tab change logging can be added here if needed
      }
    } catch (e) {
      print('MainController: Error logging tab change: $e');
    }
  }

  Future<void> _refreshCurrentTabData() async {
    try {
      switch (selectedIndex.value) {
        case 1: // Available Loads
          await loadsController.refreshLoads();
          break;
        case 2: // My Bids
          await bidsController.refreshBids();
          break;
        case 3: // Shipments
          await shipmentsController.refreshShipments();
          break;
        default:
          // Home and Profile don't need specific refresh
          break;
      }
    } catch (e) {
      print('MainController: Error refreshing tab data: $e');
    }
  }

  Future<void> refreshData() async {
    try {
      isRefreshing.value = true;

      // Refresh auth controller (driver profile)
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        // Reload driver profile to get latest data
        final updatedDriver = await FirestoreService.getDriverProfile(
          driver.firebaseUid,
        );
        if (updatedDriver != null) {
          _authController.currentDriver.value = updatedDriver;
        }
      }

      // Refresh all tab controllers
      await Future.wait([
        loadsController.refreshLoads(),
        bidsController.refreshBids(),
        shipmentsController.refreshShipments(),
      ]);

      _showSuccess('تم تحديث البيانات بنجاح');
    } catch (e) {
      print('MainController: Error refreshing data: $e');
      _showError('فشل في تحديث البيانات');
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<bool> toggleAvailability() async {
    try {
      if (isToggling.value) return false;

      isToggling.value = true;
      final driver = _authController.currentDriver.value;

      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      final currentStatus = driver.availabilityStatus;
      final newStatus = currentStatus == 'available' ? 'offline' : 'available';

      final updatedDriver = driver.copyWith(availabilityStatus: newStatus);
      _authController.currentDriver.value = updatedDriver;

      try {
        final success = await _authController.toggleAvailability();

        if (success) {
          final finalDriver = _authController.currentDriver.value;
          if (finalDriver != null) {
            final isAvailable = finalDriver.availabilityStatus == 'available';
            _showSuccess(isAvailable ? 'أصبحت متاحاً للعمل' : 'أصبحت غير متصل');
          }
          return true;
        } else {
          _authController.currentDriver.value = driver;
          _showError('فشل في تغيير حالة التوفر');
          return false;
        }
      } catch (e) {
        _authController.currentDriver.value = driver;
        print('MainController: Error toggling availability: $e');
        _showError('فشل في تغيير حالة التوفر');
        return false;
      }
    } finally {
      isToggling.value = false;
    }
  }

  Future<void> reportEmergency() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Show emergency type selection dialog
      final emergencyType = await _showEmergencyTypeDialog();
      if (emergencyType == null) return;

      // Log emergency report
      await FirestoreService.logDriverActivity(
        driver.firebaseUid,
        ActivityType.emergency,
        'تم الإبلاغ عن حالة طوارئ: $emergencyType',
        metadata: {
          'emergency_type': emergencyType,
          'location': driver.locationAddress ?? 'غير محدد',
          'latitude': driver.latitude,
          'longitude': driver.longitude,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      // Update driver status to emergency
      await FirestoreService.updateDriverStatus(
        driver.firebaseUid,
        DriverAvailabilityStatus.emergency,
      );

      _showEmergencySuccess();

      // Optionally navigate to emergency details page
      Get.toNamed('/emergency-details');
    } catch (e) {
      print('MainController: Error reporting emergency: $e');
      _showError('فشل في الإبلاغ عن الطوارئ');
    }
  }

  Future<String?> _showEmergencyTypeDialog() async {
    return await Get.dialog<String>(
      AlertDialog(
        title: const Text('نوع الطوارئ', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.car_crash, color: Colors.red),
              title: const Text('حادث سير', textDirection: TextDirection.rtl),
              onTap: () => Get.back(result: 'حادث سير'),
            ),
            ListTile(
              leading: const Icon(Icons.build, color: Colors.orange),
              title: const Text(
                'عطل في المركبة',
                textDirection: TextDirection.rtl,
              ),
              onTap: () => Get.back(result: 'عطل في المركبة'),
            ),
            ListTile(
              leading: const Icon(Icons.local_hospital, color: Colors.red),
              title: const Text('حالة طبية', textDirection: TextDirection.rtl),
              onTap: () => Get.back(result: 'حالة طبية'),
            ),
            ListTile(
              leading: const Icon(Icons.security, color: Colors.purple),
              title: const Text(
                'مشكلة أمنية',
                textDirection: TextDirection.rtl,
              ),
              onTap: () => Get.back(result: 'مشكلة أمنية'),
            ),
            ListTile(
              leading: const Icon(Icons.help, color: Colors.blue),
              title: const Text('أخرى', textDirection: TextDirection.rtl),
              onTap: () => Get.back(result: 'أخرى'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  void _showEmergencySuccess() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 32),
            const SizedBox(width: 12),
            const Text('تم الإبلاغ', textDirection: TextDirection.rtl),
          ],
        ),
        content: const Text(
          'تم إرسال بلاغ الطوارئ بنجاح. سيتم التواصل معك في أقرب وقت ممكن.\n\n'
          'للطوارئ الطبية الفورية اتصل بـ 997\n'
          'للحوادث والطوارئ اتصل بـ 999',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('حسناً', textDirection: TextDirection.rtl),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              // Open phone dialer for emergency numbers
              // launchUrl(Uri.parse('tel:997'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('اتصال فوري', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  // Navigation helpers
  void goToHome() => changeTab(0);
  void goToLoads() => changeTab(1);
  void goToBids() => changeTab(2);
  void goToShipments() => changeTab(3);
  void goToProfile() => changeTab(4);

  // Quick actions
  Future<void> quickSearchLoads(String query) async {
    changeTab(1);
    loadsController.searchLoads(query);
  }

  // Statistics getters for dashboard
  int get totalBidsCount => bidsController.totalBids;
  int get pendingBidsCount => bidsController.pendingBids;
  int get acceptedBidsCount => bidsController.acceptedBids;

  // Driver status helpers
  bool get isDriverAvailable {
    final driver = _authController.currentDriver.value;
    return driver?.availabilityStatus == 'available';
  }

  bool get isDriverBusy {
    final driver = _authController.currentDriver.value;
    return driver?.availabilityStatus == 'busy';
  }

  // App state helpers
  bool get hasInternetConnection => true; // Implement proper connectivity check

  Future<bool> checkAppUpdates() async {
    // Implement app update checking logic
    return false;
  }

  Future<void> syncOfflineData() async {
    try {
      // Implement offline data synchronization
      print('MainController: Syncing offline data...');

      // This would sync any offline changes back to Firestore
      // For now, just refresh all data
      await refreshData();
    } catch (e) {
      print('MainController: Error syncing offline data: $e');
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
    // Clean up controllers
    try {
      Get.delete<AvailableLoadsController>();
      Get.delete<MyBidsController>();
      Get.delete<ShipmentsController>();
    } catch (e) {
      print('MainController: Error cleaning up controllers: $e');
    }
    super.onClose();
  }
}
