import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../controllers/AuthController.dart';
import '../models/driver_model.dart';

class EditProfileController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();
  final ImagePicker _imagePicker = ImagePicker();

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Text controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController licenseNumberController = TextEditingController();
  final TextEditingController licenseExpiryController = TextEditingController();

  // Observable variables
  var isLoading = false.obs;
  var isSaving = false.obs;
  var selectedGender = ''.obs;
  var selectedCountry = 'Egypt'.obs;
  var profileImage = Rxn<File>();
  var hasChanges = false.obs;

  // Options
  final List<String> genderOptions = ['ذكر', 'أنثى'];
  final List<String> countryOptions = [
    'Egypt',
    'Saudi Arabia',
    'UAE',
    'Jordan',
    'Lebanon',
    'Kuwait',
    'Qatar',
    'Bahrain',
    'Oman'
  ];

  @override
  void onInit() {
    super.onInit();
    _loadDriverData();
    _setupChangeListeners();
  }

  void _loadDriverData() {
    try {
      isLoading.value = true;
      final driver = _authController.currentDriver.value;

      if (driver != null) {
        nameController.text = driver.name;
        emailController.text = driver.email;
        phoneController.text = driver.phone;
        addressController.text = driver.address ?? '';
        cityController.text = driver.city;
        stateController.text = driver.state;
        postalCodeController.text = driver.postalCode;
        dateOfBirthController.text = driver.dateOfBirth;
        licenseNumberController.text = driver.licenseNumber;
        licenseExpiryController.text = driver.licenseExpiry;

        // Convert gender from English to Arabic
        selectedGender.value = driver.gender == 'male' ? 'ذكر' : 'أنثى';
        selectedCountry.value = driver.country;

        print('EditProfileController: Driver data loaded');
      } else {
        _showError('لم يتم العثور على بيانات السائق');
      }
    } catch (e) {
      print('EditProfileController: Error loading driver data: $e');
      _showError('فشل في تحميل البيانات');
    } finally {
      isLoading.value = false;
    }
  }

  void _setupChangeListeners() {
    // Listen to text field changes
    nameController.addListener(_onFieldChanged);
    phoneController.addListener(_onFieldChanged);
    addressController.addListener(_onFieldChanged);
    cityController.addListener(_onFieldChanged);
    stateController.addListener(_onFieldChanged);
    postalCodeController.addListener(_onFieldChanged);
    dateOfBirthController.addListener(_onFieldChanged);
    licenseNumberController.addListener(_onFieldChanged);
    licenseExpiryController.addListener(_onFieldChanged);

    // Listen to dropdown changes
    ever(selectedGender, (_) => _onFieldChanged());
    ever(selectedCountry, (_) => _onFieldChanged());
    ever(profileImage, (_) => _onFieldChanged());
  }

  void _onFieldChanged() {
    hasChanges.value = true;
  }

  // Validation methods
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

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم الهاتف مطلوب';
    }
    String cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.length < 9) {
      return 'رقم الهاتف قصير جداً';
    }
    if (cleanPhone.length > 15) {
      return 'رقم الهاتف طويل جداً';
    }
    return null;
  }

  String? validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'المدينة مطلوبة';
    }
    if (value.trim().length < 2) {
      return 'اسم المدينة قصير جداً';
    }
    return null;
  }

  String? validateState(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'المحافظة/الولاية مطلوبة';
    }
    return null;
  }

  String? validatePostalCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'الرمز البريدي مطلوب';
    }
    return null;
  }

  String? validateLicenseNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'رقم رخصة القيادة مطلوب';
    }
    if (value.trim().length < 5) {
      return 'رقم الرخصة قصير جداً';
    }
    return null;
  }

  // Date pickers
  void pickDateOfBirth() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: _parseDate(dateOfBirthController.text) ??
          DateTime.now().subtract(const Duration(days: 25 * 365)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now().subtract(const Duration(days: 18 * 365)),
      helpText: 'اختر تاريخ الميلاد',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );

    if (picked != null) {
      dateOfBirthController.text = _formatDate(picked);
      HapticFeedback.lightImpact();
    }
  }

  void pickLicenseExpiry() async {
    final DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: _parseDate(licenseExpiryController.text) ??
          DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 10 * 365)),
      helpText: 'اختر تاريخ انتهاء الرخصة',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );

    if (picked != null) {
      licenseExpiryController.text = _formatDate(picked);
      HapticFeedback.lightImpact();
    }
  }

  DateTime? _parseDate(String dateString) {
    try {
      if (dateString.isEmpty) return null;
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Image picker
  void pickProfileImage() async {
    try {
      final ImageSource? source = await _showImageSourceDialog();
      if (source == null) return;

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        profileImage.value = File(image.path);
        HapticFeedback.lightImpact();
        print('EditProfileController: Profile image selected');
      }
    } catch (e) {
      print('EditProfileController: Error picking image: $e');
      _showError('فشل في اختيار الصورة');
    }
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    return await Get.dialog<ImageSource?>(
      AlertDialog(
        title: const Text('اختر مصدر الصورة', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('الكاميرا', textDirection: TextDirection.rtl),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('المعرض', textDirection: TextDirection.rtl),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  // Save profile
  void saveProfile() async {
    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      _showError('يرجى تصحيح الأخطاء أولاً');
      return;
    }

    if (!_validateAdditionalFields()) return;

    try {
      isSaving.value = true;
      HapticFeedback.lightImpact();

      // Convert gender to English
      String genderEn = selectedGender.value == 'ذكر' ? 'male' : 'female';

      // Prepare updated driver data
      final currentDriver = _authController.currentDriver.value!;
      final updatedDriver = currentDriver.copyWith(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        city: cityController.text.trim(),
        state: stateController.text.trim(),
        country: selectedCountry.value,
        postalCode: postalCodeController.text.trim(),
        dateOfBirth: dateOfBirthController.text,
        gender: genderEn,
        licenseNumber: licenseNumberController.text.trim(),
        licenseExpiry: licenseExpiryController.text,
        updatedAt: DateTime.now().toIso8601String(),
      );

      // Here you would call your backend service to update the driver
      // await _driverService.updateDriver(updatedDriver);

      // Update local data
      _authController.currentDriver.value = updatedDriver;

      // Save to local storage
      // _authController._storage.write('cached_driver_data', updatedDriver.toMap());

      hasChanges.value = false;

      _showSuccess('تم حفظ البيانات بنجاح');

      // Navigate back after a short delay
      Future.delayed(const Duration(milliseconds: 1500), () {
        Get.back();
      });

    } catch (e) {
      print('EditProfileController: Error saving profile: $e');
      _showError('فشل في حفظ البيانات. يرجى المحاولة مرة أخرى.');
    } finally {
      isSaving.value = false;
    }
  }

  bool _validateAdditionalFields() {
    if (selectedGender.value.isEmpty) {
      _showError('يرجى اختيار الجنس');
      return false;
    }
    if (dateOfBirthController.text.isEmpty) {
      _showError('يرجى اختيار تاريخ الميلاد');
      return false;
    }
    if (licenseExpiryController.text.isEmpty) {
      _showError('يرجى اختيار تاريخ انتهاء الرخصة');
      return false;
    }
    return true;
  }

  // Cancel and go back with confirmation if there are changes
  void goBack() {
    if (hasChanges.value) {
      _showUnsavedChangesDialog();
    } else {
      Get.back();
    }
  }

  void _showUnsavedChangesDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('تغييرات غير محفوظة', textDirection: TextDirection.rtl),
        content: const Text(
          'لديك تغييرات غير محفوظة. هل تريد المغادرة بدون حفظ؟',
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('البقاء', textDirection: TextDirection.rtl),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.back(); // Go back to previous screen
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('المغادرة', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'نجح',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }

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
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    postalCodeController.dispose();
    dateOfBirthController.dispose();
    licenseNumberController.dispose();
    licenseExpiryController.dispose();
    super.onClose();
  }
}