// notifications_binding.dart
import 'package:get/get.dart';
import '../controllers/NotificationController.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationController>(() => Get.find<NotificationController>());
  }
}
