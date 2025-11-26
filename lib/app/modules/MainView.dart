// main_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/MainController.dart';
import '../controllers/AuthController.dart';
import '../routes/app_pages.dart';
import 'home_view.dart';
import 'available_loads_view.dart';
import 'my_bids_view.dart';
import 'shipments_view.dart';
import 'profile_view.dart';

class MainView extends GetView<MainController> {
  const MainView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    // Check verification status on build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (authController.isVerificationPending) {
        Get.offAllNamed(Routes.PENDING_VERIFICATION);
      }
    });

    final List<Widget> pages = [
      const HomeView(),
      const AvailableLoadsView(),
      const MyBidsView(),
      const ShipmentsView(),
      const ProfileView(),
    ];

    return Obx(() {
      // Double check verification status
      if (authController.isVerificationPending) {
        return const SizedBox.shrink(); // Return empty while navigating
      }

      return Scaffold(
        body: Obx(
          () => IndexedStack(
            index: controller.currentIndex.value,
            children: pages,
          ),
        ),
        bottomNavigationBar: Obx(
          () => BottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeTab,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Get.theme.primaryColor,
            unselectedItemColor: Colors.grey,
            items: controller.navigationItems.map((item) {
              final isSelected =
                  controller.currentIndex.value ==
                  controller.navigationItems.indexOf(item);
              return BottomNavigationBarItem(
                icon: Icon(isSelected ? item.activeIcon : item.icon),
                label: item.label,
              );
            }).toList(),
          ),
        ),
      );
    });
  }
}
