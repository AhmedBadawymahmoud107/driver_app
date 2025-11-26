import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/LoadModel.dart';
import '../controllers/AuthController.dart';
import '../services/firestore_service.dart';
import '../models/DriverActivityModel.dart';

class LoadDetailsController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  late LoadModel load;

  @override
  void onInit() {
    super.onInit();
    load = Get.arguments as LoadModel;
    _incrementViewCount();
  }

  void _incrementViewCount() async {
    try {
      print(
        '👁️ LoadDetailsController: Incrementing view count for load: ${load.title}',
      );

      final driver = _authController.currentDriver.value;
      if (driver != null) {
        // Log activity for viewing load
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.viewLoad,
          'عرض تفاصيل الشحنة: ${load.title}',
          metadata: {
            'load_id': load.id,
            'load_title': load.title,
            'pickup_location': load.pickupLocation,
            'delivery_location': load.deliveryLocation,
          },
        );
        print('✅ LoadDetailsController: View activity logged successfully');
      }
    } catch (e) {
      print('💥 LoadDetailsController: Error incrementing view count: $e');
    }
  }

  Future<bool> submitBid({
    required double bidAmount,
    required DateTime estimatedPickup,
    required DateTime estimatedDelivery,
    String? notes,
    required String loadId,
  }) async {
    print('🎯 LoadDetailsController: Starting submitBid for load ${load.id}');
    print('🎯 Bid amount: $bidAmount');
    print('🎯 Notes: $notes');

    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        print('❌ LoadDetailsController: No current driver found');
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      print(
        '✅ LoadDetailsController: Driver found: ${driver.name} (${driver.firebaseUid})',
      );

      // Get driver's vehicles
      print('🚗 LoadDetailsController: Getting driver vehicles...');
      final vehicles = await FirestoreService.getDriverVehicles(
        driver.firebaseUid,
      );

      print('🚗 LoadDetailsController: Found ${vehicles.length} vehicles');

      if (vehicles.isEmpty) {
        print('❌ LoadDetailsController: No vehicles found for driver');
        _showError('يجب إضافة مركبة أولاً من الملف الشخصي');
        return false;
      }

      final primaryVehicle = vehicles.first;
      print(
        '✅ LoadDetailsController: Using vehicle: ${primaryVehicle.vehicleNumber} (${primaryVehicle.vehicleType})',
      );

      // Submit bid
      print('📤 LoadDetailsController: Submitting bid to FirestoreService...');
      final bidId = await FirestoreService.submitBid(
        loadId: load.id,
        bidAmount: bidAmount,
        estimatedPickup: estimatedPickup,
        estimatedDelivery: estimatedDelivery,
        notes: notes,
        vehicleType: primaryVehicle.vehicleType.name,
        vehicleNumber: primaryVehicle.vehicleNumber,
      );

      print(
        '📤 LoadDetailsController: FirestoreService.submitBid returned: $bidId',
      );

      if (bidId != null) {
        print(
          '✅ LoadDetailsController: Bid submitted successfully with ID: $bidId',
        );
        _showSuccessDialog();
        return true;
      } else {
        print('❌ LoadDetailsController: Bid submission returned null');
        _showError('فشل في تقديم العرض. يرجى المحاولة مرة أخرى.');
        return false;
      }
    } catch (e, stackTrace) {
      print('💥 LoadDetailsController: Exception during submitBid: $e');
      print('📚 Stack trace: $stackTrace');

      // Handle specific error messages in Arabic
      String errorMessage = 'فشل في تقديم العرض. يرجى المحاولة مرة أخرى.';
      if (e.toString().contains('already have a pending bid')) {
        errorMessage = 'لديك عرض سابق لهذه الشحنة';
      } else if (e.toString().contains('Driver not authenticated')) {
        errorMessage = 'يجب تسجيل الدخول أولاً';
      } else if (e.toString().contains('Driver profile not found')) {
        errorMessage = 'لم يتم العثور على ملف السائق';
      }

      _showError(errorMessage);
      return false;
    }
  }

  void navigateToBidPage() {
    Get.toNamed('/submit-bid', arguments: load);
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
