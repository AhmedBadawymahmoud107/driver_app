// home_binding.dart
import 'package:get/get.dart';
import '../controllers/DriverController.dart';
import '../controllers/LocationController.dart';
import '../controllers/NotificationController.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DriverController>(() => Get.find<DriverController>());
    Get.lazyPut<LocationController>(() => Get.find<LocationController>());
    Get.lazyPut<NotificationController>(() => Get.find<NotificationController>());
  }
}
