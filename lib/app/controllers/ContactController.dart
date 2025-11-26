import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/AuthController.dart';
import '../models/DriverActivityModel.dart';
import '../services/firestore_service.dart';

class ContactController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Form controllers
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  // Observable variables
  var selectedSubject = ''.obs;
  var isLoading = false.obs;

  // Subject options
  final List<String> subjects = [
    'استفسار عام',
    'مشكلة تقنية',
    'مشكلة في الدفع',
    'شكوى من العميل',
    'طلب دعم',
    'اقتراح تحسين',
    'أخرى',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadUserInfo();
  }

  void _loadUserInfo() {
    final driver = _authController.currentDriver.value;
    if (driver != null) {
      nameController.text = driver.name;
      emailController.text = driver.email;
      phoneController.text = driver.phone;
    }
  }

  void setSubject(String? subject) {
    if (subject != null) {
      selectedSubject.value = subject;
    }
  }

  Future<void> sendMessage() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    try {
      isLoading.value = true;

      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Prepare message data
      final messageData = {
        'driver_id': driver.firebaseUid,
        'driver_name': nameController.text.trim(),
        'driver_email': emailController.text.trim(),
        'driver_phone': phoneController.text.trim(),
        'subject': selectedSubject.value,
        'message': messageController.text.trim(),
        'timestamp': DateTime.now().toIso8601String(),
        'status': 'pending',
      };

      // In a real app, you would send this to your support system
      print('Contact message prepared: $messageData');

      // Log contact activity
      await FirestoreService.logDriverActivity(
        driver.firebaseUid,
        ActivityType.profileUpdate,
        'تم إرسال رسالة للدعم: ${selectedSubject.value}',
        metadata: {
          'contact_subject': selectedSubject.value,
          'message_length': messageController.text.length,
        },
      );

      // Clear form
      _clearForm();

      _showSuccess('تم إرسال رسالتك بنجاح. سيتم الرد عليك خلال 24 ساعة.');
    } catch (e) {
      print('ContactController: Error sending message: $e');
      _showError('فشل في إرسال الرسالة. يرجى المحاولة مرة أخرى.');
    } finally {
      isLoading.value = false;
    }
  }

  void _clearForm() {
    selectedSubject.value = '';
    messageController.clear();
    phoneController.clear();
    // Keep name and email as they're user info
  }

  Future<void> makePhoneCall(String phoneNumber) async {
    try {
      final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);

        // Log phone call activity
        final driver = _authController.currentDriver.value;
        if (driver != null) {
          await FirestoreService.logDriverActivity(
            driver.firebaseUid,
            ActivityType.profileUpdate,
            'تم الاتصال برقم الدعم',
            metadata: {
              'contact_method': 'phone',
              'phone_number': phoneNumber,
            },
          );
        }
      } else {
        _showError('لا يمكن فتح تطبيق الهاتف');
      }
    } catch (e) {
      print('ContactController: Error making phone call: $e');
      _showError('فشل في إجراء المكالمة');
    }
  }

  Future<void> sendEmail(String email) async {
    try {
      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: email,
        query: 'subject=استفسار من تطبيق السائقين',
      );

      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);

        // Log email activity
        final driver = _authController.currentDriver.value;
        if (driver != null) {
          await FirestoreService.logDriverActivity(
            driver.firebaseUid,
            ActivityType.profileUpdate,
            'تم فتح تطبيق البريد للتواصل',
            metadata: {
              'contact_method': 'email',
              'email_address': email,
            },
          );
        }
      } else {
        _showError('لا يمكن فتح تطبيق البريد الإلكتروني');
      }
    } catch (e) {
      print('ContactController: Error sending email: $e');
      _showError('فشل في فتح تطبيق البريد');
    }
  }

  Future<void> openMap() async {
    try {
      // Riyadh coordinates
      const latitude = 24.7136;
      const longitude = 46.6753;

      final Uri mapUri = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'
      );

      if (await canLaunchUrl(mapUri)) {
        await launchUrl(mapUri);

        // Log map activity
        final driver = _authController.currentDriver.value;
        if (driver != null) {
          await FirestoreService.logDriverActivity(
            driver.firebaseUid,
            ActivityType.profileUpdate,
            'تم فتح خريطة الموقع',
            metadata: {
              'contact_method': 'map',
              'location': 'Riyadh Office',
            },
          );
        }
      } else {
        _showError('لا يمكن فتح تطبيق الخرائط');
      }
    } catch (e) {
      print('ContactController: Error opening map: $e');
      _showError('فشل في فتح الخرائط');
    }
  }

  Future<void> openSocialMedia(String platform) async {
    try {
      final urls = {
        'twitter': 'https://twitter.com/freightapp',
        'instagram': 'https://instagram.com/freightapp',
        'facebook': 'https://facebook.com/freightapp',
        'linkedin': 'https://linkedin.com/company/freightapp',
      };

      final url = urls[platform];
      if (url != null) {
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);

          // Log social media activity
          final driver = _authController.currentDriver.value;
          if (driver != null) {
            await FirestoreService.logDriverActivity(
              driver.firebaseUid,
              ActivityType.profileUpdate,
              'تم فتح منصة التواصل: $platform',
              metadata: {
                'contact_method': 'social_media',
                'platform': platform,
              },
            );
          }
        } else {
          _showError('لا يمكن فتح الرابط');
        }
      }
    } catch (e) {
      print('ContactController: Error opening social media: $e');
      _showError('فشل في فتح منصة التواصل');
    }
  }

  // Validation methods
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال الاسم';
    }
    if (value.trim().length < 2) {
      return 'الاسم قصير جداً';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'البريد الإلكتروني غير صحيح';
    }
    return null;
  }

  String? validateMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى كتابة الرسالة';
    }
    if (value.trim().length < 10) {
      return 'الرسالة قصيرة جداً (10 أحرف على الأقل)';
    }
    if (value.trim().length > 1000) {
      return 'الرسالة طويلة جداً (1000 حرف كحد أقصى)';
    }
    return null;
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
      duration: const Duration(seconds: 4),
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
    messageController.dispose();
    super.onClose();
  }
}