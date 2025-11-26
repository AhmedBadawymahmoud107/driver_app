import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../controllers/AuthController.dart';
import '../models/DriverActivityModel.dart';
import '../services/firestore_service.dart';

class AboutController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Observable variables
  var appVersion = '1.0.0'.obs;
  var buildDate = '2024-01-15'.obs;
  var buildNumber = '1'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion.value = packageInfo.version;
      buildNumber.value = packageInfo.buildNumber;

      // You can set build date from your CI/CD process
      // For now, using a static date
      buildDate.value = '2024-01-15';

      print('AboutController: App info loaded - v${appVersion.value}+${buildNumber.value}');
    } catch (e) {
      print('AboutController: Error loading app info: $e');
      // Keep default values
    }
  }

  Future<void> openTermsOfService() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم فتح شروط الاستخدام',
          metadata: {
            'legal_document': 'terms_of_service',
          },
        );
      }

      const url = 'https://freightapp.com/terms';
      final Uri uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        // Show terms in app dialog
        _showTermsDialog();
      }
    } catch (e) {
      print('AboutController: Error opening terms of service: $e');
      _showError('فشل في فتح شروط الاستخدام');
    }
  }

  Future<void> openPrivacyPolicy() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم فتح سياسة الخصوصية',
          metadata: {
            'legal_document': 'privacy_policy',
          },
        );
      }

      const url = 'https://freightapp.com/privacy';
      final Uri uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        // Show privacy policy in app dialog
        _showPrivacyDialog();
      }
    } catch (e) {
      print('AboutController: Error opening privacy policy: $e');
      _showError('فشل في فتح سياسة الخصوصية');
    }
  }

  Future<void> openDriverAgreement() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم فتح اتفاقية السائق',
          metadata: {
            'legal_document': 'driver_agreement',
          },
        );
      }

      const url = 'https://freightapp.com/driver-agreement';
      final Uri uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        // Show driver agreement in app dialog
        _showDriverAgreementDialog();
      }
    } catch (e) {
      print('AboutController: Error opening driver agreement: $e');
      _showError('فشل في فتح اتفاقية السائق');
    }
  }

  Future<void> openLicenses() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم فتح التراخيص والموافقات',
          metadata: {
            'legal_document': 'licenses',
          },
        );
      }

      // Show Flutter licenses page
      Get.to(() => const LicensePage(
        applicationName: 'تطبيق السائقين',
        applicationVersion: '1.0.0',
      ));
    } catch (e) {
      print('AboutController: Error opening licenses: $e');
      _showError('فشل في فتح التراخيص');
    }
  }

  Future<void> checkForUpdates() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم التحقق من التحديثات',
          metadata: {
            'current_version': appVersion.value,
            'build_number': buildNumber.value,
          },
        );
      }

      // Show loading dialog
      Get.dialog(
        const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('جاري التحقق من التحديثات...', textDirection: TextDirection.rtl),
            ],
          ),
        ),
        barrierDismissible: false,
      );

      // Simulate checking for updates
      await Future.delayed(const Duration(seconds: 3));
      Get.back(); // Close loading dialog

      // In a real app, you would check with your server or app store
      final hasUpdate = false; // Simulated result
      final latestVersion = '1.0.1'; // Simulated latest version

      if (hasUpdate) {
        Get.dialog(
          AlertDialog(
            title: const Text('تحديث متاح', textDirection: TextDirection.rtl),
            content: Text(
              'يتوفر إصدار جديد من التطبيق (v$latestVersion).\n\n'
                  'هل تريد تحديثه الآن؟',
              textDirection: TextDirection.rtl,
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('لاحقاً', textDirection: TextDirection.rtl),
              ),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  _downloadUpdate();
                },
                child: const Text('تحديث الآن', textDirection: TextDirection.rtl),
              ),
            ],
          ),
        );
      } else {
        _showSuccess('التطبيق محدث بآخر إصدار (v${appVersion.value})');
      }
    } catch (e) {
      Get.back(); // Close any open dialogs
      print('AboutController: Error checking for updates: $e');
      _showError('فشل في التحقق من التحديثات');
    }
  }

  Future<void> _downloadUpdate() async {
    try {
      // In a real app, you would redirect to app store or download update
      const androidUrl = 'https://play.google.com/store/apps/details?id=com.freightapp.driver';
      const iosUrl = 'https://apps.apple.com/app/freight-driver/id123456789';

      final url = GetPlatform.isAndroid ? androidUrl : iosUrl;
      final Uri uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showError('لا يمكن فتح متجر التطبيقات');
      }
    } catch (e) {
      print('AboutController: Error downloading update: $e');
      _showError('فشل في فتح صفحة التحديث');
    }
  }

  Future<void> shareApp() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم مشاركة التطبيق',
          metadata: {
            'share_method': 'native_share',
          },
        );
      }

      const appUrl = 'https://freightapp.com/download';
      const shareText = '''
🚛 تطبيق الشحن والنقل - للسائقين

التطبيق الأول في المملكة لربط السائقين بأصحاب البضائع

✅ شحنات متنوعة ومتاحة على مدار الساعة
✅ نظام عروض تنافسية
✅ دفع آمن وسريع
✅ تتبع الرحلات GPS
✅ دعم فني متاح 24/7

حمّل التطبيق الآن:
$appUrl

#الشحن #النقل #السائقين #السعودية
''';

      await Share.share(
        shareText,
        subject: 'تطبيق الشحن والنقل - للسائقين',
      );
    } catch (e) {
      print('AboutController: Error sharing app: $e');
      _showError('فشل في مشاركة التطبيق');
    }
  }

  void _showTermsDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('شروط الاستخدام', textDirection: TextDirection.rtl),
        content: const SingleChildScrollView(
          child: Text(
            '''
شروط الاستخدام لتطبيق الشحن والنقل

1. القبول بالشروط
باستخدام هذا التطبيق، فإنك توافق على الالتزام بهذه الشروط والأحكام.

2. الخدمات المقدمة
يوفر التطبيق منصة لربط السائقين بأصحاب البضائع لتسهيل عمليات النقل والشحن.

3. التزامات المستخدم
- تقديم معلومات صحيحة ودقيقة
- الالتزام بقوانين المرور والسلامة
- احترام العملاء والتعامل بمهنية

4. المسؤولية
الشركة غير مسؤولة عن أي أضرار قد تنجم عن استخدام التطبيق.

5. التعديل على الشروط
تحتفظ الشركة بالحق في تعديل هذه الشروط في أي وقت.

للشروط الكاملة، يرجى زيارة موقعنا الإلكتروني.
            ''',
            textDirection: TextDirection.rtl,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('سياسة الخصوصية', textDirection: TextDirection.rtl),
        content: const SingleChildScrollView(
          child: Text(
            '''
سياسة الخصوصية لتطبيق الشحن والنقل

1. جمع المعلومات
نجمع المعلومات التالية:
- معلومات التسجيل (الاسم، البريد الإلكتروني، رقم الهاتف)
- معلومات المركبة والترخيص
- بيانات الموقع أثناء الرحلات
- معلومات الاستخدام والأداء

2. استخدام المعلومات
نستخدم معلوماتك لـ:
- تقديم خدمات النقل والشحن
- تحسين التطبيق وتطوير ميزات جديدة
- التواصل معك بشأن الخدمة
- ضمان الأمان والامتثال للقوانين

3. مشاركة المعلومات
لا نشارك معلوماتك الشخصية مع أطراف ثالثة إلا:
- بموافقتك الصريحة
- لتقديم الخدمات المطلوبة
- عند الضرورة القانونية

4. حماية البيانات
نطبق معايير الأمان العالية لحماية بياناتك.

5. حقوقك
يمكنك طلب الوصول إلى بياناتك أو تعديلها أو حذفها.

للسياسة الكاملة، يرجى زيارة موقعنا الإلكتروني.
            ''',
            textDirection: TextDirection.rtl,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  void _showDriverAgreementDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('اتفاقية السائق', textDirection: TextDirection.rtl),
        content: const SingleChildScrollView(
          child: Text(
            '''
اتفاقية السائق لتطبيق الشحن والنقل

1. العلاقة التعاقدية
هذه الاتفاقية تحدد العلاقة بين السائق والمنصة كمقاول مستقل.

2. متطلبات السائق
- رخصة قيادة سارية المفعول
- تأمين ساري للمركبة
- استمارة مركبة صالحة
- فحص دوري للمركبة
- سجل قيادة نظيف

3. التزامات السائق
- الالتزام بمواعيد الاستلام والتسليم
- التعامل بمهنية مع العملاء
- الحفاظ على البضائع المنقولة
- اتباع قوانين المرور والسلامة

4. نظام الدفع
- يحصل السائق على نسبة من قيمة الشحنة
- يتم الدفع خلال 24-48 ساعة من إتمام الرحلة
- خصم رسوم المنصة حسب التعرفة المعلنة

5. إنهاء الاتفاقية
يمكن لأي من الطرفين إنهاء الاتفاقية بإشعار مسبق.

للاتفاقية الكاملة، يرجى زيارة موقعنا الإلكتروني.
            ''',
            textDirection: TextDirection.rtl,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق', textDirection: TextDirection.rtl),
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
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.error, color: Colors.red),
    );
  }

  @override
  void onClose() {
    super.onClose();
  }
}