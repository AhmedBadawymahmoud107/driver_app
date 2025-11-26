import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/AuthController.dart';
import '../models/DriverActivityModel.dart';
import '../services/firestore_service.dart';

class HelpController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Popular FAQs
  final List<Map<String, String>> popularFAQs = [
    {
      'question': 'كيف أبدأ في قبول الشحنات؟',
      'answer': 'بعد التحقق من حسابك، يمكنك تصفح الشحنات المتاحة من خلال تبويب "الشحنات المتاحة" وتقديم عروضك على الشحنات المناسبة لمركبتك.'
    },
    {
      'question': 'متى أستلم أرباحي؟',
      'answer': 'يتم تحويل الأرباح إلى حسابك البنكي خلال 24-48 ساعة من إكمال الرحلة وتأكيد العميل للتسليم.'
    },
    {
      'question': 'كيف أرفع المستندات المطلوبة؟',
      'answer': 'اذهب إلى "الملف الشخصي" ثم "المستندات والوثائق" وارفع كل مستند بصيغة PDF أو صورة واضحة.'
    },
    {
      'question': 'ماذا أفعل في حالة الطوارئ أثناء الرحلة؟',
      'answer': 'استخدم زر الطوارئ في التطبيق للإبلاغ الفوري، أو اتصل بخدمة العملاء على 920001234.'
    },
    {
      'question': 'كيف أضيف مركبة جديدة؟',
      'answer': 'اذهب إلى "معلومات المركبة" واضغط على زر الإضافة لتسجيل مركبة جديدة مع المستندات المطلوبة.'
    },
  ];

  Future<void> callSupport() async {
    try {
      final Uri phoneUri = Uri(scheme: 'tel', path: '920001234');
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);

        // Log support call activity
        final driver = _authController.currentDriver.value;
        if (driver != null) {
          await FirestoreService.logDriverActivity(
            driver.firebaseUid,
            ActivityType.profileUpdate,
            'تم الاتصال بخدمة العملاء',
            metadata: {
              'contact_method': 'phone',
              'phone_number': '920001234',
            },
          );
        }
      } else {
        _showError('لا يمكن فتح تطبيق الهاتف');
      }
    } catch (e) {
      print('HelpController: Error making phone call: $e');
      _showError('فشل في إجراء المكالمة');
    }
  }

  Future<void> startLiveChat() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Log chat start activity
      await FirestoreService.logDriverActivity(
        driver.firebaseUid,
        ActivityType.profileUpdate,
        'تم بدء دردشة مع خدمة العملاء',
        metadata: {
          'contact_method': 'live_chat',
        },
      );

      // Navigate to chat screen or open external chat
      Get.toNamed('/live-chat');

    } catch (e) {
      print('HelpController: Error starting live chat: $e');
      _showError('فشل في بدء الدردشة');
    }
  }

  Future<void> reportIssue() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Show issue reporting dialog
      await Get.dialog(
        AlertDialog(
          title: const Text('الإبلاغ عن مشكلة', textDirection: TextDirection.rtl),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'اختر نوع المشكلة:',
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 16),
              ...[
                'مشكلة تقنية في التطبيق',
                'مشكلة في الدفع',
                'مشكلة مع العميل',
                'مشكلة في التوثيق',
                'أخرى',
              ].map((issue) => ListTile(
                title: Text(issue, textDirection: TextDirection.rtl),
                onTap: () {
                  Get.back();
                  _handleIssueReport(issue);
                },
              )).toList(),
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
    } catch (e) {
      print('HelpController: Error reporting issue: $e');
      _showError('فشل في الإبلاغ عن المشكلة');
    }
  }

  Future<void> _handleIssueReport(String issueType) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        // Log issue report
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم الإبلاغ عن مشكلة: $issueType',
          metadata: {
            'issue_type': issueType,
            'report_timestamp': DateTime.now().toIso8601String(),
          },
        );
      }

      // Navigate to detailed issue reporting form
      Get.toNamed('/report-issue', arguments: {'issueType': issueType});

    } catch (e) {
      print('HelpController: Error handling issue report: $e');
      _showError('فشل في معالجة البلاغ');
    }
  }

  Future<void> requestReview() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return;
      }

      // Show review request dialog
      await Get.dialog(
        AlertDialog(
          title: const Text('طلب مراجعة', textDirection: TextDirection.rtl),
          content: const Text(
            'اختر نوع المراجعة المطلوبة:',
            textDirection: TextDirection.rtl,
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('إلغاء', textDirection: TextDirection.rtl),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                _handleReviewRequest('account_review');
              },
              child: const Text('مراجعة الحساب', textDirection: TextDirection.rtl),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                _handleReviewRequest('document_review');
              },
              child: const Text('مراجعة المستندات', textDirection: TextDirection.rtl),
            ),
          ],
        ),
      );
    } catch (e) {
      print('HelpController: Error requesting review: $e');
      _showError('فشل في طلب المراجعة');
    }
  }

  Future<void> _handleReviewRequest(String reviewType) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        // Log review request
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم طلب مراجعة: $reviewType',
          metadata: {
            'review_type': reviewType,
            'request_timestamp': DateTime.now().toIso8601String(),
          },
        );
      }

      _showSuccess('تم إرسال طلب المراجعة. سيتم التواصل معك قريباً.');
    } catch (e) {
      print('HelpController: Error handling review request: $e');
      _showError('فشل في معالجة طلب المراجعة');
    }
  }

  Future<void> watchTutorial(String tutorialId) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        // Log tutorial view
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم مشاهدة الفيديو التعليمي: $tutorialId',
          metadata: {
            'tutorial_id': tutorialId,
          },
        );
      }

      // In a real app, you would open the video player or external link
      _showSuccess('جاري فتح الفيديو التعليمي...');

      // Navigate to tutorial player or open external link
      final tutorialUrls = {
        'getting-started': 'https://youtu.be/tutorial1',
        'accepting-loads': 'https://youtu.be/tutorial2',
        'payment-system': 'https://youtu.be/tutorial3',
      };

      final url = tutorialUrls[tutorialId];
      if (url != null) {
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      }
    } catch (e) {
      print('HelpController: Error watching tutorial: $e');
      _showError('فشل في فتح الفيديو التعليمي');
    }
  }

  Future<void> openGuide(String guideId) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        // Log guide view
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم فتح دليل: $guideId',
          metadata: {
            'guide_id': guideId,
          },
        );
      }

      // Navigate to guide content
      Get.toNamed('/guide', arguments: {'guideId': guideId});

    } catch (e) {
      print('HelpController: Error opening guide: $e');
      _showError('فشل في فتح الدليل');
    }
  }

  void searchHelp(String query) {
    if (query.trim().isEmpty) return;

    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        // Log search activity
        FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.profileUpdate,
          'تم البحث في المساعدة: $query',
          metadata: {
            'search_query': query,
          },
        );
      }

      // Filter FAQs based on search query
      final results = popularFAQs.where((faq) =>
      faq['question']!.toLowerCase().contains(query.toLowerCase()) ||
          faq['answer']!.toLowerCase().contains(query.toLowerCase())
      ).toList();

      // Show search results
      Get.dialog(
        AlertDialog(
          title: Text('نتائج البحث: "$query"', textDirection: TextDirection.rtl),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: results.isNotEmpty
                ? ListView.builder(
              itemCount: results.length,
              itemBuilder: (context, index) {
                final faq = results[index];
                return ExpansionTile(
                  title: Text(
                    faq['question']!,
                    textDirection: TextDirection.rtl,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        faq['answer']!,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ],
                );
              },
            )
                : const Center(
              child: Text(
                'لم يتم العثور على نتائج',
                textDirection: TextDirection.rtl,
              ),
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
    } catch (e) {
      print('HelpController: Error searching help: $e');
      _showError('فشل في البحث');
    }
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