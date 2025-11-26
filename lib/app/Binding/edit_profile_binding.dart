// edit_profile_binding.dart
import 'package:get/get.dart';
import '../controllers/DriverController.dart';

class EditProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DriverController>(() => Get.find<DriverController>());
  }
}
