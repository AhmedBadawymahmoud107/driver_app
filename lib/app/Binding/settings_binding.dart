
// settings_binding.dart
import 'package:get/get.dart';
import '../controllers/AppController.dart';
import '../controllers/DriverController.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppController>(() => Get.find<AppController>());
    Get.lazyPut<DriverController>(() => Get.find<DriverController>());
  }
}
