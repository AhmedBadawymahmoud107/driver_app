// ==================== BINDINGS ====================

// splash_binding.dart
import 'package:get/get.dart';
import '../controllers/AppController.dart';
import '../controllers/AuthController.dart';
import '../controllers/SplashController.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AppController>(AppController());
    Get.put<AuthController>(AuthController());
    Get.put<SplashController>(SplashController());
  }
}
















