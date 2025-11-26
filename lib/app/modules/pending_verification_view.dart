import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/AuthController.dart';
import '../routes/app_pages.dart';

class PendingVerificationView extends StatelessWidget {
  const PendingVerificationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.hourglass_empty,
                  size: 60,
                  color: Colors.orange[700],
                ),
              ),
              const SizedBox(height: 32),

              // Title
              const Text(
                'بياناتك قيد المراجعة',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Message
              const Text(
                'مرحباً بك أيها السائق!\n\n'
                'تم استلام طلب التسجيل الخاص بك، '
                'وأن بياناتك قيد المراجعة حاليًا.\n\n'
                'سيتم إشعارك فور اكتمال عملية التحقق من وثائقك.\n\n'
                'يرجى المحاولة مرة أخرى لاحقاً.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: Colors.black54,
                ),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Check status button
              ElevatedButton.icon(
                onPressed: () async {
                  // Refresh driver data to check verification status
                  final driver = authController.currentDriver.value;
                  if (driver != null) {
                    await authController.refreshDriverData();
                    final updatedDriver = authController.currentDriver.value;
                    if (updatedDriver != null) {
                      if (updatedDriver.verificationStatus == 'accepted' ||
                          updatedDriver.verificationStatus == 'approved') {
                        // Navigate to main screen
                        Get.offAllNamed(Routes.MAIN);
                      } else {
                        // Still pending, show snackbar
                        Get.snackbar(
                          'قيد المراجعة',
                          'لا تزال بياناتك قيد المراجعة',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.orange[100],
                          colorText: Colors.orange[800],
                          duration: const Duration(seconds: 2),
                        );
                      }
                    }
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text(
                  'التحقق من الحالة',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Logout button
              TextButton(
                onPressed: () async {
                  await authController.logout();
                },
                child: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
