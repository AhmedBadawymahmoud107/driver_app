import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;

import '../models/DriverActivityModel.dart';
import '../models/LoadModel.dart';
import '../models/vehicle_model.dart';
import '../models/driver_model.dart';
import '../controllers/AuthController.dart';
import '../services/firestore_service.dart';

class AvailableLoadsController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  var availableLoads = <LoadModel>[].obs;
  var urgentLoads = <LoadModel>[].obs;
  var nearbyLoads = <LoadModel>[].obs;
  var filteredLoads = <LoadModel>[].obs;
  var isLoading = false.obs;
  var isRefreshing = false.obs;

  var selectedVehicleType = Rxn<VehicleType>();
  var selectedDistance = ''.obs;
  var selectedLocation = ''.obs;
  var minBudget = 0.0.obs;
  var maxBudget = 0.0.obs;
  var showUrgentOnly = false.obs;
  var showNearbyOnly = false.obs;
  var searchQuery = ''.obs;

  StreamSubscription<List<LoadModel>>? _availableLoadsStream;
  StreamSubscription<List<LoadModel>>? _urgentLoadsStream;
  StreamSubscription<List<LoadModel>>? _nearbyLoadsStream;

  var driverLocation = Rxn<Map<String, double>>();
  var totalLoadsCount = 0.obs;
  var filteredLoadsCount = 0.obs;
  var urgentLoadsCount = 0.obs;
  var nearbyLoadsCount = 0.obs;

  final List<String> distanceRanges = [
    'جميع المسافات',
    'أقل من 50 كم',
    '50-100 كم',
    '100-300 كم',
    'أكثر من 300 كم',
  ];

  final List<String> cities = [
    'جميع المدن',
    'الرياض',
    'جدة',
    'الدمام',
    'مكة المكرمة',
    'المدينة المنورة',
    'الطائف',
    'الخبر',
    'القطيف',
    'تبوك',
    'أبها',
    'الخرج',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadDriverLocation();
    _initializeStreams();
    _setupFilterListeners();
  }

  @override
  void onClose() {
    _disposeStreams();
    super.onClose();
  }

  Future<bool> submitBid({
    required LoadModel load,
    required double bidAmount,
    required DateTime estimatedPickup,
    required DateTime estimatedDelivery,
    String? notes,
  }) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      final vehicles = await FirestoreService.getDriverVehicles(
        driver.firebaseUid,
      );

      if (vehicles.isEmpty) {
        _showError('يجب إضافة مركبة أولاً من الملف الشخصي');
        return false;
      }

      final primaryVehicle = vehicles.first;

      final bidId = await FirestoreService.submitBid(
        loadId: load.id,
        bidAmount: bidAmount,
        estimatedPickup: estimatedPickup,
        estimatedDelivery: estimatedDelivery,
        notes: notes,
        vehicleType: primaryVehicle.vehicleType.name,
        vehicleNumber: primaryVehicle.vehicleNumber,
      );

      if (bidId != null) {
        _showSuccessDialog();
        return true;
      } else {
        _showError('فشل في تقديم العرض. يرجى المحاولة مرة أخرى.');
        return false;
      }
    } catch (e) {
      String errorMessage = 'فشل في تقديم العرض. يرجى المحاولة مرة أخرى.';
      if (e.toString().contains('already have a pending bid')) {
        errorMessage = 'لديك عرض سابق لهذه الشحنة';
      }
      _showError(errorMessage);
      return false;
    }
  }

  Future<void> viewLoadDetails(LoadModel load) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.viewLoad,
          'عرض تفاصيل الشحنة: ${load.title}',
          metadata: {'load_id': load.id, 'load_title': load.title},
        );
      }
      Get.toNamed('/load-details', arguments: {'load': load});
    } catch (e) {
      print('Error: $e');
    }
  }

  void _initializeStreams() {
    print('🚀 Initializing streams...');
    isLoading.value = true;

    _availableLoadsStream = FirestoreService.streamAvailableLoads(limit: 100)
        .listen(
          (loads) {
            print('📦 Received ${loads.length} loads');
            availableLoads.value = loads;
            totalLoadsCount.value = loads.length;
            applyFilters();
            isLoading.value = false;
          },
          onError: (error) {
            print('❌ Error: $error');
            isLoading.value = false;
            _showError('فشل في تحميل الشحنات');
          },
        );

    _urgentLoadsStream = FirestoreService.streamUrgentLoads(limit: 20).listen((
      loads,
    ) {
      urgentLoads.value = loads;
      urgentLoadsCount.value = loads.length;
    });

    _setupNearbyLoadsStream();
  }

  void _setupNearbyLoadsStream() {
    final location = driverLocation.value;
    if (location != null) {
      final lat = location['lat'] ?? 0.0;
      final lng = location['lng'] ?? 0.0;

      if (lat != 0.0 && lng != 0.0) {
        _nearbyLoadsStream =
            FirestoreService.streamNearbyLoads(
              driverLat: lat,
              driverLng: lng,
              radiusKm: 50.0,
              limit: 30,
            ).listen((loads) {
              nearbyLoads.value = loads;
              nearbyLoadsCount.value = loads.length;
            });
      }
    }
  }

  void _loadDriverLocation() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver?.latitude != null && driver?.longitude != null) {
        driverLocation.value = {
          'lat': driver!.latitude!,
          'lng': driver.longitude!,
        };
        _setupNearbyLoadsStream();
      }
    } catch (e) {
      print('Error loading location: $e');
    }
  }

  void _setupFilterListeners() {
    ever(selectedVehicleType, (_) => applyFilters());
    ever(selectedDistance, (_) => applyFilters());
    ever(selectedLocation, (_) => applyFilters());
    ever(minBudget, (_) => applyFilters());
    ever(maxBudget, (_) => applyFilters());
    ever(showUrgentOnly, (_) => applyFilters());
    ever(showNearbyOnly, (_) => applyFilters());
    ever(searchQuery, (_) => applyFilters());
  }

  void _disposeStreams() {
    _availableLoadsStream?.cancel();
    _urgentLoadsStream?.cancel();
    _nearbyLoadsStream?.cancel();
  }

  Future<void> refreshLoads() async {
    try {
      isRefreshing.value = true;
      _disposeStreams();
      _initializeStreams();
      _showSuccess('تم تحديث الشحنات بنجاح');
    } catch (e) {
      _showError('فشل في تحديث الشحنات');
    } finally {
      isRefreshing.value = false;
    }
  }

  void applyFilters() {
    List<LoadModel> filtered = List.from(availableLoads);

    if (selectedVehicleType.value != null) {
      filtered = filtered
          .where((load) => load.vehicleType == selectedVehicleType.value)
          .toList();
    }

    if (selectedDistance.value.isNotEmpty &&
        selectedDistance.value != 'جميع المسافات') {
      filtered = filtered
          .where((load) => _matchesDistanceRange(load, selectedDistance.value))
          .toList();
    }

    if (selectedLocation.value.isNotEmpty &&
        selectedLocation.value != 'جميع المدن') {
      filtered = filtered
          .where(
            (load) =>
                load.pickupLocation.contains(selectedLocation.value) ||
                load.deliveryLocation.contains(selectedLocation.value),
          )
          .toList();
    }

    if (minBudget.value > 0) {
      filtered = filtered
          .where((load) => load.budget >= minBudget.value)
          .toList();
    }

    if (maxBudget.value > 0) {
      filtered = filtered
          .where((load) => load.budget <= maxBudget.value)
          .toList();
    }

    if (showUrgentOnly.value) {
      filtered = filtered.where((load) => load.isUrgent).toList();
    }

    if (showNearbyOnly.value && driverLocation.value != null) {
      final driverLat = driverLocation.value!['lat']!;
      final driverLng = driverLocation.value!['lng']!;

      filtered = filtered.where((load) {
        if (load.pickupCoordinates == null) return false;
        final pickupLat = load.pickupCoordinates!['lat'] ?? 0.0;
        final pickupLng = load.pickupCoordinates!['lng'] ?? 0.0;
        final distance = _calculateDistance(
          driverLat,
          driverLng,
          pickupLat,
          pickupLng,
        );
        return distance <= 50.0;
      }).toList();
    }

    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      filtered = filtered
          .where(
            (load) =>
                load.title.toLowerCase().contains(query) ||
                load.pickupLocation.toLowerCase().contains(query) ||
                load.deliveryLocation.toLowerCase().contains(query) ||
                (load.description?.toLowerCase().contains(query) ?? false),
          )
          .toList();
    }

    filtered.sort((a, b) {
      if (a.isUrgent && !b.isUrgent) return -1;
      if (!a.isUrgent && b.isUrgent) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });

    filteredLoads.value = filtered;
    filteredLoadsCount.value = filtered.length;
  }

  bool _matchesDistanceRange(LoadModel load, String distanceRange) {
    final distance = load.distance ?? 0;
    switch (distanceRange) {
      case 'أقل من 50 كم':
        return distance < 50;
      case '50-100 كم':
        return distance >= 50 && distance <= 100;
      case '100-300 كم':
        return distance > 100 && distance <= 300;
      case 'أكثر من 300 كم':
        return distance > 300;
      default:
        return true;
    }
  }

  double _calculateDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const double earthRadius = 6371;
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lng2 - lng1);
    final double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) => degrees * (math.pi / 180);

  void setVehicleTypeFilter(VehicleType? type) =>
      selectedVehicleType.value = type;
  void setDistanceFilter(String? distance) =>
      selectedDistance.value = distance ?? '';
  void setLocationFilter(String? location) =>
      selectedLocation.value = location ?? '';
  void setBudgetRange(double min, double max) {
    minBudget.value = min;
    maxBudget.value = max;
  }

  void toggleUrgentFilter(bool value) => showUrgentOnly.value = value;
  void toggleNearbyFilter(bool value) => showNearbyOnly.value = value;
  void searchLoads(String query) => searchQuery.value = query;

  void clearFilters() {
    selectedVehicleType.value = null;
    selectedDistance.value = '';
    selectedLocation.value = '';
    minBudget.value = 0.0;
    maxBudget.value = 0.0;
    showUrgentOnly.value = false;
    showNearbyOnly.value = false;
    searchQuery.value = '';
    _showSuccess('تم مسح جميع الفلاتر');
  }

  void _showSuccessDialog() async {
    // Wait a bit to ensure the bid dialog is closed first
    await Future.delayed(const Duration(milliseconds: 100));

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 64,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'تم تقديم العرض بنجاح!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 12),
              Text(
                'تم تقديم عرضك بنجاح للشحنة.\nستتلقى إشعاراً عند الرد على عرضك.',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'حسناً',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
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
}
