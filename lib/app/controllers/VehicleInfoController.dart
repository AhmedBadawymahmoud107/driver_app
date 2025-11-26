import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/DriverActivityModel.dart';
import '../models/vehicle_model.dart';
import '../controllers/AuthController.dart';
import '../services/firestore_service.dart';

class VehicleInfoController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Observable variables
  var vehicles = <VehicleModel>[].obs;
  var isLoading = false.obs;
  var isRefreshing = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadVehicles();
    _setupRealTimeUpdates();
  }

  void _setupRealTimeUpdates() {
    final driver = _authController.currentDriver.value;
    if (driver != null) {
      FirestoreService.driverVehiclesStream(driver.firebaseUid).listen(
        (vehicleList) {
          vehicles.value = vehicleList;
          print(
            'VehicleInfoController: Real-time update - ${vehicleList.length} vehicles',
          );
        },
        onError: (error) {
          print('VehicleInfoController: Stream error: $error');
          _showError('فشل في تحديث البيانات تلقائياً');
        },
      );
    }
  }

  Future<void> loadVehicles() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        print('VehicleInfoController: No driver found');
        return;
      }

      isLoading.value = true;
      print('VehicleInfoController: Loading vehicles...');

      final vehicleList = await FirestoreService.getDriverVehicles(
        driver.firebaseUid,
      );
      vehicles.value = vehicleList;

      print('VehicleInfoController: Loaded ${vehicleList.length} vehicles');
    } catch (e) {
      print('VehicleInfoController: Error loading vehicles: $e');
      _showError('فشل في تحميل المركبات. يرجى المحاولة مرة أخرى.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshVehicles() async {
    try {
      isRefreshing.value = true;
      await loadVehicles();
      _showSuccess('تم تحديث قائمة المركبات');
    } catch (e) {
      print('VehicleInfoController: Error refreshing vehicles: $e');
      _showError('فشل في تحديث المركبات');
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<bool> addVehicle(VehicleModel vehicle) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      // Validate vehicle data
      final validationErrors = FirestoreService.validateVehicleData(vehicle);
      if (validationErrors.isNotEmpty) {
        _showError(validationErrors.values.first);
        return false;
      }

      print('VehicleInfoController: Adding vehicle ${vehicle.vehicleNumber}');

      // Add driver ID to vehicle
      final vehicleWithDriver = vehicle.copyWith(driverId: driver.firebaseUid);

      final vehicleId = await FirestoreService.addVehicle(vehicleWithDriver);

      if (vehicleId != null) {
        // Log vehicle addition activity
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم إضافة مركبة جديدة: ${vehicle.vehicleNumber}',
          metadata: {
            'vehicle_id': vehicleId,
            'vehicle_number': vehicle.vehicleNumber,
            'vehicle_type': vehicle.vehicleType.name,
          },
        );

        _showSuccess('تم إضافة المركبة بنجاح');
        return true;
      } else {
        _showError('فشل في إضافة المركبة');
        return false;
      }
    } catch (e) {
      print('VehicleInfoController: Error adding vehicle: $e');
      _showError('فشل في إضافة المركبة. يرجى المحاولة مرة أخرى.');
      return false;
    }
  }

  Future<bool> updateVehicle(VehicleModel vehicle) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      // Validate vehicle data
      final validationErrors = FirestoreService.validateVehicleData(vehicle);
      if (validationErrors.isNotEmpty) {
        _showError(validationErrors.values.first);
        return false;
      }

      print('VehicleInfoController: Updating vehicle ${vehicle.id}');

      final success = await FirestoreService.updateVehicle(vehicle);

      if (success) {
        // Log vehicle update activity
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم تحديث معلومات المركبة: ${vehicle.vehicleNumber}',
          metadata: {
            'vehicle_id': vehicle.id,
            'vehicle_number': vehicle.vehicleNumber,
          },
        );

        _showSuccess('تم تحديث المركبة بنجاح');
        return true;
      } else {
        _showError('فشل في تحديث المركبة');
        return false;
      }
    } catch (e) {
      print('VehicleInfoController: Error updating vehicle: $e');
      _showError('فشل في تحديث المركبة. يرجى المحاولة مرة أخرى.');
      return false;
    }
  }

  Future<bool> deleteVehicle(String vehicleId) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      // Find vehicle for logging
      final vehicle = vehicles.firstWhereOrNull((v) => v.id == vehicleId);

      print('VehicleInfoController: Deleting vehicle $vehicleId');

      final success = await FirestoreService.deleteVehicle(vehicleId);

      if (success) {
        // Log vehicle deletion activity
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم حذف المركبة: ${vehicle?.vehicleNumber ?? vehicleId}',
          metadata: {
            'vehicle_id': vehicleId,
            'vehicle_number': vehicle?.vehicleNumber,
          },
        );

        _showSuccess('تم حذف المركبة بنجاح');
        return true;
      } else {
        _showError('فشل في حذف المركبة');
        return false;
      }
    } catch (e) {
      print('VehicleInfoController: Error deleting vehicle: $e');
      _showError('فشل في حذف المركبة. يرجى المحاولة مرة أخرى.');
      return false;
    }
  }

  VehicleModel? getVehicleById(String vehicleId) {
    return vehicles.firstWhereOrNull((v) => v.id == vehicleId);
  }

  List<VehicleModel> getVehiclesByType(VehicleType type) {
    return vehicles.where((v) => v.vehicleType == type).toList();
  }

  VehicleModel? get primaryVehicle {
    return vehicles.isNotEmpty ? vehicles.first : null;
  }

  bool get hasVehicles => vehicles.isNotEmpty;

  int get vehicleCount => vehicles.length;

  double get totalCapacity {
    return vehicles.fold(0.0, (sum, vehicle) => sum + vehicle.loadCapacity);
  }

  // Get pending vehicles
  List<VehicleModel> get pendingVehicles {
    return vehicles
        .where((v) => v.approvalStatus == VehicleApprovalStatus.pending)
        .toList();
  }

  // Get approved vehicles
  List<VehicleModel> get approvedVehicles {
    return vehicles
        .where((v) => v.approvalStatus == VehicleApprovalStatus.approved)
        .toList();
  }

  // Get rejected vehicles
  List<VehicleModel> get rejectedVehicles {
    return vehicles
        .where((v) => v.approvalStatus == VehicleApprovalStatus.rejected)
        .toList();
  }

  Map<VehicleType, int> get vehicleTypeDistribution {
    final distribution = <VehicleType, int>{};
    for (final vehicle in vehicles) {
      distribution[vehicle.vehicleType] =
          (distribution[vehicle.vehicleType] ?? 0) + 1;
    }
    return distribution;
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
