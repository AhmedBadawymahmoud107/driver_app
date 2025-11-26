import 'package:get/get.dart';
import '../controllers/EditProfileController.dart';

class EditProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditProfileController>(
          () => EditProfileController(),
      fenix: true,
    );
  }
}