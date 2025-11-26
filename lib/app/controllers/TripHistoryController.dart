import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../controllers/AuthController.dart';
import '../models/DriverActivityModel.dart';
import '../services/firestore_service.dart';

class TripHistoryController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Observable variables
  var trips = <Map<String, dynamic>>[].obs;
  var filteredTrips = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var selectedFilter = 'all'.obs;

  // Statistics
  var totalTrips = 0.obs;
  var totalEarnings = 0.0.obs;
  var averageEarnings = 0.0.obs;
  var completionRate = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadTripHistory();

    // Setup listener for filter changes
    ever(selectedFilter, (_) => applyFilter());
  }

  Future<void> loadTripHistory() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        print('TripHistoryController: No driver found');
        return;
      }

      isLoading.value = true;
      print('TripHistoryController: Loading trip history...');

      // Load driver activities that are trip-related
      final activities = await FirestoreService.getDriverActivities(
        driver.firebaseUid,
        limit: 100,
      );

      // Convert activities to trip format
      final tripData = _convertActivitiesToTrips(activities);
      trips.value = tripData;

      _calculateStatistics();
      applyFilter();

      print('TripHistoryController: Loaded ${tripData.length} trips');
    } catch (e) {
      print('TripHistoryController: Error loading trip history: $e');
      _showError('فشل في تحميل سجل الرحلات. يرجى المحاولة مرة أخرى.');
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> _convertActivitiesToTrips(List<ActivityModel> activities) {
    final tripActivities = activities.where((activity) =>
    activity.type == ActivityType.tripCompletion ||
        activity.type == ActivityType.tripCancellation
    ).toList();

    return tripActivities.map((activity) {
      final metadata = activity.metadata ?? {};
      return {
        'id': activity.id,
        'title': activity.description,
        'status': activity.type == ActivityType.tripCompletion ? 'completed' : 'cancelled',
        'startDate': activity.timestamp,
        'endDate': activity.timestamp,
        'earnings': metadata['earnings'] ?? 0.0,
        'pickupLocation': metadata['pickup_location'] ?? 'غير محدد',
        'deliveryLocation': metadata['delivery_location'] ?? 'غير محدد',
        'weight': metadata['weight'] ?? 0.0,
        'vehicleType': metadata['vehicle_type'] ?? 'غير محدد',
        'rating': metadata['rating'],
        'customerFeedback': metadata['feedback'],
      };
    }).toList();
  }

  Future<void> refreshTrips() async {
    try {
      await loadTripHistory();
      _showSuccess('تم تحديث سجل الرحلات');
    } catch (e) {
      print('TripHistoryController: Error refreshing trips: $e');
      _showError('فشل في تحديث السجل');
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  void applyFilter() {
    List<Map<String, dynamic>> filtered = List.from(trips);

    switch (selectedFilter.value) {
      case 'completed':
        filtered = filtered.where((trip) => trip['status'] == 'completed').toList();
        break;
      case 'cancelled':
        filtered = filtered.where((trip) => trip['status'] == 'cancelled').toList();
        break;
      case 'this_month':
        final now = DateTime.now();
        final startOfMonth = DateTime(now.year, now.month, 1);
        filtered = filtered.where((trip) {
          final tripDate = trip['startDate'] as DateTime;
          return tripDate.isAfter(startOfMonth);
        }).toList();
        break;
      case 'all':
      default:
      // No filtering needed
        break;
    }

    // Sort by date (newest first)
    filtered.sort((a, b) =>
        (b['startDate'] as DateTime).compareTo(a['startDate'] as DateTime));

    filteredTrips.value = filtered;
    print('TripHistoryController: Applied filter ${selectedFilter.value}, showing ${filtered.length} trips');
  }

  void _calculateStatistics() {
    totalTrips.value = trips.length;

    final completedTrips = trips.where((trip) => trip['status'] == 'completed').toList();
    final totalEarningsValue = completedTrips.fold(0.0, (sum, trip) =>
    sum + (trip['earnings'] as double? ?? 0.0));

    totalEarnings.value = totalEarningsValue;
    averageEarnings.value = completedTrips.isNotEmpty
        ? totalEarningsValue / completedTrips.length
        : 0.0;
    completionRate.value = trips.isNotEmpty
        ? (completedTrips.length / trips.length) * 100
        : 0.0;
  }

  Future<void> showFilterDialog() async {
    await Get.dialog(
      AlertDialog(
        title: const Text('تصفية الرحلات', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildFilterOption('الكل', 'all'),
            _buildFilterOption('مكتملة', 'completed'),
            _buildFilterOption('ملغاة', 'cancelled'),
            _buildFilterOption('هذا الشهر', 'this_month'),
            _buildFilterOption('آخر 30 يوم', 'last_30_days'),
            _buildFilterOption('آخر 3 أشهر', 'last_3_months'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOption(String title, String filter) {
    return Obx(() => RadioListTile<String>(
      title: Text(title, textDirection: TextDirection.rtl),
      value: filter,
      groupValue: selectedFilter.value,
      onChanged: (value) {
        if (value != null) {
          setFilter(value);
          Get.back();
        }
      },
    ));
  }

  Future<void> exportTripHistory() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Prepare export data
      final exportData = {
        'driver_info': {
          'name': driver.name,
          'email': driver.email,
          'phone': driver.phone,
        },
        'export_date': DateTime.now().toIso8601String(),
        'total_trips': totalTrips.value,
        'total_earnings': totalEarnings.value,
        'average_earnings': averageEarnings.value,
        'completion_rate': completionRate.value,
        'trips': trips.map((trip) => {
          ...trip,
          'startDate': (trip['startDate'] as DateTime).toIso8601String(),
          'endDate': (trip['endDate'] as DateTime?)?.toIso8601String(),
        }).toList(),
      };

      // Log export activity
      await FirestoreService.logDriverActivity(
        driver.firebaseUid,
        ActivityType.profileUpdate,
        'تم تصدير سجل الرحلات',
        metadata: {
          'export_format': 'json',
          'trips_count': trips.length,
        },
      );

      // In a real app, you would save this to a file or send via email
      print('Export data prepared: ${exportData.keys}');

      _showSuccess('تم تحضير البيانات للتصدير');
    } catch (e) {
      print('TripHistoryController: Error exporting trip history: $e');
      _showError('فشل في تصدير البيانات');
    }
  }

  Future<void> downloadInvoice(String tripId) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      final trip = trips.firstWhereOrNull((t) => t['id'] == tripId);
      if (trip == null) {
        _showError('لم يتم العثور على الرحلة');
        return;
      }

      // Log invoice download activity
      await FirestoreService.logDriverActivity(
        driver.firebaseUid,
        ActivityType.profileUpdate,
        'تم تحميل فاتورة الرحلة',
        metadata: {
          'trip_id': tripId,
          'earnings': trip['earnings'],
        },
      );

      // In a real app, you would generate and download the actual invoice
      _showSuccess('تم تحميل الفاتورة');
    } catch (e) {
      print('TripHistoryController: Error downloading invoice: $e');
      _showError('فشل في تحميل الفاتورة');
    }
  }

  // Analytics methods
  Map<String, dynamic> getTripStatsByPeriod(DateTime start, DateTime end) {
    final periodTrips = trips.where((trip) {
      final tripDate = trip['startDate'] as DateTime;
      return tripDate.isAfter(start) && tripDate.isBefore(end);
    }).toList();

    final completedTrips = periodTrips.where((trip) =>
    trip['status'] == 'completed').toList();

    final earnings = completedTrips.fold(0.0, (sum, trip) =>
    sum + (trip['earnings'] as double? ?? 0.0));

    return {
      'total_trips': periodTrips.length,
      'completed_trips': completedTrips.length,
      'cancelled_trips': periodTrips.length - completedTrips.length,
      'total_earnings': earnings,
      'average_earnings': completedTrips.isNotEmpty ? earnings / completedTrips.length : 0.0,
      'completion_rate': periodTrips.isNotEmpty ? (completedTrips.length / periodTrips.length) * 100 : 0.0,
    };
  }

  List<Map<String, dynamic>> getTopEarningTrips({int limit = 5}) {
    final completedTrips = trips.where((trip) => trip['status'] == 'completed').toList();
    completedTrips.sort((a, b) =>
        (b['earnings'] as double).compareTo(a['earnings'] as double));
    return completedTrips.take(limit).toList();
  }

  Map<String, int> getTripsByMonth() {
    final tripsByMonth = <String, int>{};
    for (final trip in trips) {
      final date = trip['startDate'] as DateTime;
      final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      tripsByMonth[monthKey] = (tripsByMonth[monthKey] ?? 0) + 1;
    }
    return tripsByMonth;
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