// register_binding.dart
import 'package:get/get.dart';

import '../controllers/AuthController.dart';


class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
  }
}