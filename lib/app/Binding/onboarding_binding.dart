// onboarding_binding.dart
import 'package:get/get.dart';

import '../controllers/AppController.dart';


class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppController>(() => AppController());
  }
}
