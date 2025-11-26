import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';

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
  final TextEditingController confirmPasswordController =
      TextEditingController();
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

  // Image paths for documents (URLs after upload)
  var idFrontImage = Rxn<String>();
  var idBackImage = Rxn<String>();
  var licenseFrontImage = Rxn<String>();
  var licenseBackImage = Rxn<String>();

  // Temporary local file paths before upload
  var idFrontImagePath = Rxn<String>();
  var idBackImagePath = Rxn<String>();
  var licenseFrontImagePath = Rxn<String>();
  var licenseBackImagePath = Rxn<String>();

  final List<String> genderOptions = ['ذكر', 'أنثى'];
  final List<String> countryOptions = [
    'Egypt',
    'Saudi Arabia',
    'UAE',
    'Jordan',
    'Lebanon',
  ];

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
      dateOfBirthController.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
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
      selectedLicenseExpiry.value =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      HapticFeedback.lightImpact();
    }
  }

  /// Remove image (allow user to change it)
  void removeImage(String imageType) {
    switch (imageType) {
      case 'id_front':
        idFrontImagePath.value = null;
        idFrontImage.value = null;
        break;
      case 'id_back':
        idBackImagePath.value = null;
        idBackImage.value = null;
        break;
      case 'license_front':
        licenseFrontImagePath.value = null;
        licenseFrontImage.value = null;
        break;
      case 'license_back':
        licenseBackImagePath.value = null;
        licenseBackImage.value = null;
        break;
    }
  }

  /// Pick image for documents
  void pickImage(String imageType) async {
    try {
      final ImagePicker picker = ImagePicker();

      // Show options to pick from camera or gallery
      final ImageSource? source = await Get.dialog<ImageSource>(
        AlertDialog(
          title: const Text(
            'اختر مصدر الصورة',
            textDirection: TextDirection.rtl,
          ),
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

      if (source == null) return;

      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 75, // Reduced from 80 for faster uploads
        maxWidth: 1600, // Reduced from 1920 for faster uploads
        maxHeight: 1600, // Reduced from 1920 for faster uploads
      );

      if (image != null) {
        // Store local file path temporarily, upload after authentication
        await _storeImageLocally(image.path, imageType);
      }
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء اختيار الصورة: $e',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Store image locally (will be uploaded after authentication)
  Future<void> _storeImageLocally(String imagePath, String imageType) async {
    try {
      // Validate file exists
      final file = File(imagePath);
      if (!await file.exists()) {
        Get.snackbar(
          'خطأ',
          'الملف غير موجود. يرجى المحاولة مرة أخرى.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
          duration: const Duration(seconds: 2),
        );
        return;
      }

      // Validate file size (max 10MB)
      final fileSize = await file.length();
      if (fileSize > 10 * 1024 * 1024) {
        Get.snackbar(
          'خطأ',
          'حجم الصورة كبير جداً. الحد الأقصى 10 ميجابايت.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
          duration: const Duration(seconds: 2),
        );
        return;
      }

      // Store local path temporarily (also set in image var for UI display)
      switch (imageType) {
        case 'id_front':
          idFrontImagePath.value = imagePath;
          idFrontImage.value = imagePath; // Store path for UI preview
          break;
        case 'id_back':
          idBackImagePath.value = imagePath;
          idBackImage.value = imagePath; // Store path for UI preview
          break;
        case 'license_front':
          licenseFrontImagePath.value = imagePath;
          licenseFrontImage.value = imagePath; // Store path for UI preview
          break;
        case 'license_back':
          licenseBackImagePath.value = imagePath;
          licenseBackImage.value = imagePath; // Store path for UI preview
          break;
      }

      // Image stored successfully - UI will update automatically via Obx
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'حدث خطأ أثناء اختيار الصورة: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Upload image to Firebase Storage (called after authentication)
  Future<void> uploadImageToFirebase(
    String imagePath,
    String imageType, {
    bool showDialog = false,
  }) async {
    try {
      // Validate file exists
      final file = File(imagePath);
      if (!await file.exists()) {
        if (showDialog) {
          Get.snackbar(
            'خطأ',
            'الملف غير موجود. يرجى المحاولة مرة أخرى.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red[100],
            colorText: Colors.red[800],
            duration: const Duration(seconds: 2),
          );
        }
        throw Exception('الملف غير موجود');
      }

      // Validate file size (max 10MB)
      final fileSize = await file.length();
      if (fileSize > 10 * 1024 * 1024) {
        if (showDialog) {
          Get.snackbar(
            'خطأ',
            'حجم الصورة كبير جداً. الحد الأقصى 10 ميجابايت.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red[100],
            colorText: Colors.red[800],
            duration: const Duration(seconds: 2),
          );
        }
        throw Exception('حجم الصورة كبير جداً');
      }

      if (showDialog) {
        Get.dialog(
          AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text(
                  'جاري رفع الصورة...',
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          barrierDismissible: false,
        );
      }

      // Get current user UID (must be authenticated)
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (showDialog) {
          Get.back(); // Close loading dialog if shown
        }
        throw Exception('المستخدم غير مسجل الدخول. يرجى المحاولة مرة أخرى.');
      }

      final FirebaseStorage storage = FirebaseStorage.instance;
      final String fileName =
          '${DateTime.now().millisecondsSinceEpoch}_$imageType.jpg';
      // Use user-specific path for better organization and security
      final Reference ref = storage.ref().child(
        'driver_documents/${user.uid}/$fileName',
      );

      // Set metadata for better handling
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        cacheControl: 'max-age=3600',
      );

      // Upload file with timeout and proper error handling
      final UploadTask uploadTask = ref.putFile(file, metadata);

      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;
        print('Upload progress: ${(progress * 100).toStringAsFixed(1)}%');
      });

      // Wait for upload to complete with timeout
      final TaskSnapshot snapshot = await uploadTask
          .timeout(
            const Duration(minutes: 5),
            onTimeout: () {
              uploadTask.cancel();
              throw Exception('انتهت مهلة رفع الصورة. يرجى المحاولة مرة أخرى.');
            },
          )
          .catchError((error) {
            // Handle specific Firebase Storage errors
            if (error is FirebaseException) {
              switch (error.code) {
                case 'object-not-found':
                  throw Exception(
                    'المسار غير موجود. يرجى التحقق من إعدادات التخزين.',
                  );
                case 'unauthorized':
                  throw Exception(
                    'لا توجد صلاحية للرفع. يرجى التحقق من إعدادات الأمان.',
                  );
                case 'canceled':
                  throw Exception('تم إلغاء عملية الرفع.');
                case 'unknown':
                  throw Exception('حدث خطأ غير معروف أثناء الرفع.');
                default:
                  throw Exception(
                    'فشل رفع الصورة: ${error.message ?? error.code}',
                  );
              }
            }
            throw error;
          });

      // Verify upload completed successfully
      if (snapshot.state != TaskState.success) {
        throw Exception('فشل رفع الصورة. الحالة: ${snapshot.state}');
      }

      // Get download URL with timeout
      final String downloadUrl = await snapshot.ref.getDownloadURL().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('انتهت مهلة الحصول على رابط الصورة.');
        },
      );

      // Update the appropriate image path
      switch (imageType) {
        case 'id_front':
          idFrontImage.value = downloadUrl;
          break;
        case 'id_back':
          idBackImage.value = downloadUrl;
          break;
        case 'license_front':
          licenseFrontImage.value = downloadUrl;
          break;
        case 'license_back':
          licenseBackImage.value = downloadUrl;
          break;
      }

      if (showDialog) {
        Get.back(); // Close loading dialog if shown
      }

      if (!showDialog) {
        print('RegisterController: Successfully uploaded $imageType');
      } else {
        Get.snackbar(
          'نجح',
          'تم رفع الصورة بنجاح',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green[100],
          colorText: Colors.green[800],
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      if (showDialog) {
        Get.back(); // Close loading dialog if shown
      }
      String errorMessage = 'حدث خطأ أثناء رفع الصورة';

      if (e is Exception) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      } else if (e is String) {
        errorMessage = e;
      }

      print('RegisterController: Upload error for $imageType: $e');

      if (showDialog) {
        Get.snackbar(
          'خطأ',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red[100],
          colorText: Colors.red[800],
          duration: const Duration(seconds: 3),
        );
      }
      rethrow; // Re-throw to handle in calling function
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

    // Validate that all required images are selected
    if (idFrontImagePath.value == null ||
        idBackImagePath.value == null ||
        licenseFrontImagePath.value == null ||
        licenseBackImagePath.value == null) {
      _showError('يرجى اختيار جميع الصور المطلوبة');
      return;
    }

    // Show loading dialog
    Get.dialog(
      AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text(
              'جاري إنشاء الحساب ورفع الصور...',
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );

    try {
      // First, create the user account (this authenticates the user)
      final success = await _authController.register(
        emailController.text.trim(),
        passwordController.text,
        nameController.text.trim(),
        additionalData: {}, // Will be updated after image upload
      );

      if (!success) {
        Get.back(); // Close loading dialog
        // Clear password fields for security
        passwordController.clear();
        confirmPasswordController.clear();
        HapticFeedback.mediumImpact();
        return;
      }

      // Now upload images after authentication
      await _uploadAllImages();

      // Get the current user's UID
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        Get.back(); // Close loading dialog
        _showError('فشل في الحصول على معرف المستخدم');
        return;
      }

      // Prepare driver data with uploaded image URLs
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

        // Document images (now with URLs)
        'id_front_image': idFrontImage.value,
        'id_back_image': idBackImage.value,
        'license_front_image': licenseFrontImage.value,
        'license_back_image': licenseBackImage.value,

        // Approval status
        'approval_status': 'pending',
        'approval_note': '',
        'approved_at': null,
      };

      // Update driver document with image URLs
      await FirebaseFirestore.instance
          .collection('drivers')
          .doc(user.uid)
          .update(driverData);

      Get.back(); // Close loading dialog

      // Navigate to Add Vehicle screen instead of main
      _showWelcomeDialog();
    } catch (e) {
      Get.back(); // Close loading dialog
      _showError('حدث خطأ أثناء رفع الصور: $e');
      print('RegisterController: Error during registration: $e');
    }
  }

  /// Upload all images after authentication (in parallel for faster upload)
  Future<void> _uploadAllImages() async {
    final List<Future<void>> uploadTasks = [];

    if (idFrontImagePath.value != null) {
      uploadTasks.add(
        uploadImageToFirebase(idFrontImagePath.value!, 'id_front').catchError((
          e,
        ) {
          print('RegisterController: Error uploading id_front: $e');
          throw Exception('فشل رفع صورة بطاقة الهوية الأمامية: $e');
        }),
      );
    }
    if (idBackImagePath.value != null) {
      uploadTasks.add(
        uploadImageToFirebase(idBackImagePath.value!, 'id_back').catchError((
          e,
        ) {
          print('RegisterController: Error uploading id_back: $e');
          throw Exception('فشل رفع صورة بطاقة الهوية الخلفية: $e');
        }),
      );
    }
    if (licenseFrontImagePath.value != null) {
      uploadTasks.add(
        uploadImageToFirebase(
          licenseFrontImagePath.value!,
          'license_front',
        ).catchError((e) {
          print('RegisterController: Error uploading license_front: $e');
          throw Exception('فشل رفع صورة رخصة القيادة الأمامية: $e');
        }),
      );
    }
    if (licenseBackImagePath.value != null) {
      uploadTasks.add(
        uploadImageToFirebase(
          licenseBackImagePath.value!,
          'license_back',
        ).catchError((e) {
          print('RegisterController: Error uploading license_back: $e');
          throw Exception('فشل رفع صورة رخصة القيادة الخلفية: $e');
        }),
      );
    }

    // Upload all images in parallel (much faster than sequential)
    if (uploadTasks.isNotEmpty) {
      await Future.wait(uploadTasks);
    }
  }

  /// Show welcome dialog and navigate to Add Vehicle
  void _showWelcomeDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue, size: 30),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'تم إنشاء الحساب!',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ),
        content: const Text(
          'تم إرسال بياناتك بنجاح للتوثيق.\n'
          'سيتم مراجعة الوثائق في غضون 24 ساعة.\n\n'
          'ستتلقى إشعاراً عند تفعيل حسابك.',
          style: TextStyle(fontSize: 16),
          textDirection: TextDirection.rtl,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.offAllNamed('/login'); // Navigate to login
            },
            child: const Text(
              'تسجيل الدخول',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
    Get.offAllNamed(
      Routes.ADD_VEHICLE,
      arguments: {'isRegistrationFlow': true, 'fromRegistration': true},
    );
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
        title: const Text('الشروط والأحكام', textDirection: TextDirection.rtl),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'شروط تطبيق السائقين',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
            child: const Text('فهمت', textDirection: TextDirection.rtl),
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
