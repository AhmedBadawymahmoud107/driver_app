import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../routes/app_pages.dart';

class AppController extends GetxController {
  final GetStorage _storage = GetStorage();

  // Observable variables
  var isFirstTime = true.obs;
  var isLoading = false.obs;
  var isDarkMode = false.obs;
  var selectedLanguage = 'en'.obs;

  // Storage keys
  static const String firstTimeKey = 'is_first_time';
  static const String darkModeKey = 'dark_mode';
  static const String languageKey = 'selected_language';

  @override
  void onInit() {
    super.onInit();
    _loadAppSettings();
  }

  void _loadAppSettings() {
    isFirstTime.value = _storage.read(firstTimeKey) ?? true;
    isDarkMode.value = _storage.read(darkModeKey) ?? false;
    selectedLanguage.value = _storage.read(languageKey) ?? 'en';
  }

  void setFirstTime(bool value) {
    isFirstTime.value = value;
    _storage.write(firstTimeKey, value);
  }

  void setLoading(bool value) {
    isLoading.value = value;
  }

  void toggleDarkMode() {
    isDarkMode.value = !isDarkMode.value;
    _storage.write(darkModeKey, isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  void setLanguage(String languageCode) {
    selectedLanguage.value = languageCode;
    _storage.write(languageKey, languageCode);
    // Update app locale
    var locale = Locale(languageCode);
    Get.updateLocale(locale);
  }

  void navigateBasedOnAuthState() {
    if (isFirstTime.value) {
      Get.offAllNamed(Routes.ONBOARDING);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }
}