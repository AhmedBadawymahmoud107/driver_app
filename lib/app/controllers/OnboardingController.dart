import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_pages.dart';
import 'AppController.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  late final AppController _appController;

  var currentPage = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  void _initializeController() {
    try {
      _appController = Get.find<AppController>();
    } catch (e) {
      print('OnboardingController: Error finding AppController: $e');
      _appController = Get.put(AppController());
    }
  }

  List<Map<String, dynamic>> get onboardingPages {
    return [
      {
        'title': 'مرحباً بك في سائق البضائع',
        'description': 'إدارة توصيل البضائع بكفاءة وتتبع تقدمك في الوقت الفعلي.',
        'icon': Icons.local_shipping,
      },
      {
        'title': 'تحسين مساراتك',
        'description': 'احصل على أفضل المسارات لتوصيلاتك ووفر الوقت وتكاليف الوقود.',
        'icon': Icons.route,
      },
      {
        'title': 'التزم بمواعيدك',
        'description': 'لا تفوت أي توصيل مع نظام الجدولة الذكي والإشعارات.',
        'icon': Icons.schedule,
      },
    ];
  }

  bool get isLastPage => currentPage.value == onboardingPages.length - 1;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (isLastPage) {
      _finishOnboarding();
    } else {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void skip() {
    _finishOnboarding();
  }

  void _finishOnboarding() {
    try {
      _appController.setFirstTime(false);
      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      print('OnboardingController: Error finishing onboarding: $e');
      // Fallback navigation
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}