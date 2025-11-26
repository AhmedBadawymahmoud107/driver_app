// documents_binding.dart
import 'package:get/get.dart';
import '../controllers/DriverController.dart';

class DocumentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DriverController>(() => Get.find<DriverController>());
  }
}
