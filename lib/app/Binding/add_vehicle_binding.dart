import 'package:get/get.dart';

import '../controllers/AddVehicleController.dart';
import '../controllers/DriverController.dart';

class AddVehicleBinding extends Bindings {
  @override
  void dependencies() {
    // Only create if it doesn't exist
    if (!Get.isRegistered<DriverController>()) {
      Get.lazyPut<DriverController>(() => DriverController());
    }

    Get.lazyPut<AddVehicleController>(() => AddVehicleController());
  }
}