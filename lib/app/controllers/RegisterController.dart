import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../routes/app_pages.dart';
import 'AuthController.dart';

class RegisterController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController licenseController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  var isPasswordHidden = true.obs;
  var isConfirmPasswordHidden = true.obs;
  var isLoading = false.obs;
  var acceptTerms = false.obs;
  var selectedGender = ''.obs;
  var selectedCountry = 'Egypt'.obs;
  var selectedLicenseExpiry = ''.obs;

  final List<String> genderOptions = ['ذكر', 'أنثى'];
  final List<String> countryOptions = ['Egypt', 'Saudi Arabia', 'UAE', 'Jordan', 'Lebanon'];

  @override
  void onInit() {
    super.onInit();
    // Listen to auth controller loading state
    ever(_authController.isLoading, (bool loading) {
      isLoading.value = loading;
    });
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
    HapticFeedback.lightImpact();
  }

  /// Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordHidden.value = !isConfirmPasswordHidden.value;
    HapticFeedback.lightImpact();
  }

  /// Toggle accept terms
  void toggleAcceptTerms(bool? value) {
    acceptTerms.value = value ?? false;
    HapticFeedback.lightImpact();
  }

  /// Select gender
  void selectGender(String gender) {
    selectedGender.value = gender;
    HapticFeedback.lightImpact();
  }

  /// Select country
  void selectCountry(String country) {
    selectedCountry.value = country;
    HapticFeedback.lightImpact();
  }

  /// Pick date of birth
  void pickDateOfBirth() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now().subtract(const Duration(days: 18 * 365)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now().subtract(const Duration(days: 18 * 365)),
      helpText: 'اختر تاريخ الميلاد',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );

    if (picked != null) {
      dateOfBirthController.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      HapticFeedback.lightImpact();
    }
  }

  /// Pick license expiry date
  void pickLicenseExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 10 * 365)),
      helpText: 'اختر تاريخ انتهاء الرخصة',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );

    if (picked != null) {
      selectedLicenseExpiry.value = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      HapticFeedback.lightImpact();
    }
  }

  /// Validate name
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'الاسم الكامل مطلوب';
    }
    if (value.trim().length < 2) {
      return 'يجب أن يكون الاسم حرفين على الأقل';
    }
    if (value.trim().length > 50) {
      return 'الاسم طويل جداً';
    }
    if (!RegExp(r'^[a-zA-Zأ-ي\s]+$').hasMatch(value.trim())) {
      return 'الاسم يجب أن يحتوي على أحرف فقط';
    }
    return null;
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

  /// Validate phone
  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    // Remove any non-digit characters for validation
    String cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');

    if (cleanPhone.length < 9) {
      return 'رقم الهاتف قصير جداً';
    }
    if (cleanPhone.length > 15) {
      return 'رقم الهاتف طويل جداً';
    }
    return null;
  }

  /// Validate license number
  String? validateLicense(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم رخصة القيادة مطلوب';
    }
    if (value.trim().length < 5) {
      return 'رقم الرخصة قصير جداً';
    }
    if (value.trim().length > 20) {
      return 'رقم الرخصة طويل جداً';
    }
    return null;
  }

  /// Validate city
  String? validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'المدينة مطلوبة';
    }
    if (value.trim().length < 2) {
      return 'اسم المدينة قصير جداً';
    }
    return null;
  }

  /// Validate state
  String? validateState(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'المحافظة/الولاية مطلوبة';
    }
    if (value.trim().length < 2) {
      return 'اسم المحافظة قصير جداً';
    }
    return null;
  }

  /// Validate postal code
  String? validatePostalCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'الرمز البريدي مطلوب';
    }
    if (value.trim().length < 3) {
      return 'الرمز البريدي قصير جداً';
    }
    return null;
  }

  /// Validate password
  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'كلمة المرور مطلوبة';
    }
    if (value.length < 8) {
      return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
    }
    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(value)) {
      return 'كلمة المرور يجب أن تحتوي على أحرف كبيرة وصغيرة وأرقام';
    }
    return null;
  }

  /// Validate confirm password
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'تأكيد كلمة المرور مطلوب';
    }
    if (value != passwordController.text) {
      return 'كلمات المرور غير متطابقة';
    }
    return null;
  }

  /// Validate additional fields
  bool _validateAdditionalFields() {
    if (selectedGender.value.isEmpty) {
      _showError('يرجى اختيار الجنس');
      return false;
    }
    if (dateOfBirthController.text.isEmpty) {
      _showError('يرجى اختيار تاريخ الميلاد');
      return false;
    }
    if (selectedLicenseExpiry.value.isEmpty) {
      _showError('يرجى اختيار تاريخ انتهاء الرخصة');
      return false;
    }
    return true;
  }

  /// Register function - creates driver account and navigates to Add Vehicle
  void register() async {
    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      _showError('يرجى تصحيح الأخطاء أولاً');
      return;
    }

    if (!_validateAdditionalFields()) {
      return;
    }

    if (!acceptTerms.value) {
      _showError('يجب الموافقة على الشروط والأحكام');
      return;
    }

    HapticFeedback.lightImpact();

    // Convert gender to English for database
    String genderEn = selectedGender.value == 'ذكر' ? 'male' : 'female';

    // Prepare driver data matching your database structure
    final driverData = {
      'phone': phoneController.text.trim(),
      'city': cityController.text.trim(),
      'state': stateController.text.trim(),
      'country': selectedCountry.value,
      'postal_code': postalCodeController.text.trim(),
      'address': addressController.text.trim(),
      'date_of_birth': dateOfBirthController.text,
      'gender': genderEn,
      'license_number': licenseController.text.trim(),
      'license_expiry': selectedLicenseExpiry.value,
      'issuing_state': stateController.text.trim(),
    };

    final success = await _authController.register(
      emailController.text.trim(),
      passwordController.text,
      nameController.text.trim(),
      additionalData: driverData,
    );

    if (success) {
      // Navigate to Add Vehicle screen instead of main
      _showWelcomeDialog();
    } else {
      // Clear password fields for security
      passwordController.clear();
      confirmPasswordController.clear();
      HapticFeedback.mediumImpact();
    }
  }

  /// Show welcome dialog and navigate to Add Vehicle
  void _showWelcomeDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 30,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'مرحباً بك!',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ),
        content: const Text(
          'تم إنشاء حسابك بنجاح!\n\nللبدء في استقبال الشحنات، يرجى إضافة معلومات مركبتك الأولى.',
          style: TextStyle(fontSize: 16),
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              _navigateToAddVehicle();
            },
            child: const Text(
              'إضافة مركبة',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              _navigateToMainWithoutVehicle();
            },
            child: Text(
              'تخطي الآن',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Navigate to Add Vehicle screen with registration context
  void _navigateToAddVehicle() {
    // Pass a parameter indicating this is part of registration flow
    Get.offAllNamed(Routes.ADD_VEHICLE, arguments: {
      'isRegistrationFlow': true,
      'fromRegistration': true,
    });
  }

  /// Navigate to main screen without adding vehicle (skip option)
  void _navigateToMainWithoutVehicle() {
    Get.offAllNamed(Routes.MAIN);

    // Show info message about adding vehicle later
    Future.delayed(const Duration(milliseconds: 500), () {
      Get.snackbar(
        'تذكير',
        'يمكنك إضافة مركبتك لاحقاً من الملف الشخصي لبدء استقبال الشحنات',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue[100],
        colorText: Colors.blue[800],
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        icon: const Icon(Icons.info, color: Colors.blue),
      );
    });
  }

  /// Show terms and conditions
  void showTermsAndConditions() {
    Get.dialog(
      AlertDialog(
        title: const Text(
          'الشروط والأحكام',
          textDirection: TextDirection.rtl,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'شروط تطبيق السائقين',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 16),
              const Text(
                '1. يجب أن تكون حاصلاً على رخصة قيادة سارية المفعول\n'
                    '2. يجب التحقق من جميع الوثائق المطلوبة\n'
                    '3. الالتزام بقوانين المرور والسلامة\n'
                    '4. توفير خدمة عملاء ممتازة\n'
                    '5. المحافظة على سرية بيانات العملاء\n'
                    '6. الالتزام بمواعيد التسليم المحددة\n'
                    '7. الحفاظ على المركبة في حالة جيدة\n'
                    '8. عدم استخدام التطبيق لأغراض غير قانونية\n'
                    '9. احترام العملاء والتعامل بأدب\n'
                    '10. الإبلاغ عن أي مشاكل فوراً',
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'فهمت',
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  /// Show error message
  void _showError(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[800],
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.error, color: Colors.red),
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    licenseController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    cityController.dispose();
    stateController.dispose();
    postalCodeController.dispose();
    dateOfBirthController.dispose();
    addressController.dispose();
    super.onClose();
  }
}