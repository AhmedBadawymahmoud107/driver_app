
// main_binding.dart
import 'package:get/get.dart';

import '../controllers/AuthController.dart';
import '../controllers/DriverController.dart';
import '../controllers/LocationController.dart';
import '../controllers/MainController.dart';
import '../controllers/NotificationController.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<DriverController>(DriverController(), permanent: true);
    Get.put<LocationController>(LocationController(), permanent: true);
    Get.put<NotificationController>(NotificationController(), permanent: true);
    Get.put<MainController>(MainController());
  }
}
