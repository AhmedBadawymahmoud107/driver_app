import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'AuthController.dart';

class LoginController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  var isPasswordHidden = true.obs;
  var isLoading = false.obs;
  var rememberMe = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Listen to auth controller loading state
    ever(_authController.isLoading, (bool loading) {
      isLoading.value = loading;
    });

    _loadSavedCredentials();
  }

  void _loadSavedCredentials() {
    // Load saved email if remember me was checked
    final savedEmail = GetStorage().read('saved_email');
    final wasRemembered = GetStorage().read('remember_me') ?? false;

    if (wasRemembered && savedEmail != null) {
      emailController.text = savedEmail;
      rememberMe.value = true;
    }
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
    HapticFeedback.lightImpact();
  }

  /// Toggle remember me
  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
    HapticFeedback.lightImpact();
  }

  /// Validate email
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'يرجى إدخال عنوان بريد إلكتروني صحيح';
    }
    return null;
  }

  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    return null;
  }

  /// Login function
  void login() async {
    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    HapticFeedback.lightImpact();

    final success = await _authController.login(
      emailController.text.trim(),
      passwordController.text,
    );

    if (success) {
      // Save credentials if remember me is checked
      if (rememberMe.value) {
        _saveCredentials();
      } else {
        _clearSavedCredentials();
      }
    } else {
      // Clear password field for security
      passwordController.clear();
      HapticFeedback.mediumImpact();
    }
  }

  void _saveCredentials() {
    GetStorage().write('saved_email', emailController.text.trim());
    GetStorage().write('remember_me', true);
  }

  void _clearSavedCredentials() {
    GetStorage().remove('saved_email');
    GetStorage().write('remember_me', false);
  }

  /// Forgot password function
  void forgotPassword() {
    if (emailController.text.trim().isEmpty) {
      Get.snackbar(
        'تنبيه',
        'يرجى إدخال البريد الإلكتروني أولاً',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange[100],
        colorText: Colors.orange[800],
        icon: Icon(Icons.warning, color: Colors.orange[600]),
      );
      return;
    }

    _authController.resetPassword(emailController.text.trim());
  }

  /// Navigate to register
  void goToRegister() {
    Get.toNamed('/register');
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}