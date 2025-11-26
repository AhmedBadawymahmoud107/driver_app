import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/HelpController.dart';
import '../theme/app_theme.dart';


class HelpView extends GetView<HelpController> {
  const HelpView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(HelpController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'مركز المساعدة',
          textDirection: TextDirection.rtl,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildFAQSection(),
            const SizedBox(height: 24),
            _buildContactSupport(),
            const SizedBox(height: 24),
            _buildUserGuides(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'إجراءات سريعة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'اتصل بنا',
                Icons.phone,
                Colors.green,
                    () => controller.callSupport(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'دردشة مباشرة',
                Icons.chat,
                Colors.blue,
                    () => controller.startLiveChat(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'الإبلاغ عن مشكلة',
                Icons.report_problem,
                Colors.orange,
                    () => controller.reportIssue(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'طلب مراجعة',
                Icons.rate_review,
                Colors.purple,
                    () => controller.requestReview(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'الأسئلة الشائعة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textDirection: TextDirection.rtl,
            ),
            TextButton(
              onPressed: () => Get.toNamed('/faq'),
              child: const Text(
                'عرض الكل',
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...controller.popularFAQs.map((faq) => _buildFAQItem(faq)).toList(),
      ],
    );
  }

  Widget _buildFAQItem(Map<String, String> faq) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          faq['question'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.w600),
          textDirection: TextDirection.rtl,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              faq['answer'] ?? '',
              style: TextStyle(color: Colors.grey[700]),
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSupport() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تواصل مع الدعم',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.phone, color: AppTheme.primaryColor),
                title: const Text('اتصل بنا', textDirection: TextDirection.rtl),
                subtitle: const Text('متاح 24/7', textDirection: TextDirection.rtl),
                trailing: const Text('920001234', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: controller.callSupport,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.email, color: AppTheme.primaryColor),
                title: const Text('البريد الإلكتروني', textDirection: TextDirection.rtl),
                subtitle: const Text('الرد خلال 24 ساعة', textDirection: TextDirection.rtl),
                trailing: const Text('support@app.com', style: TextStyle(fontWeight: FontWeight.bold)),
                onTap: (){},
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.chat, color: AppTheme.primaryColor),
                title: const Text('دردشة مباشرة', textDirection: TextDirection.rtl),
                subtitle: const Text('متاح من 8 ص - 10 م', textDirection: TextDirection.rtl),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: controller.startLiveChat,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserGuides() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'أدلة المستخدم',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.play_circle_outline, color: AppTheme.primaryColor),
                title: const Text('كيفية بدء استخدام التطبيق', textDirection: TextDirection.rtl),
                subtitle: const Text('فيديو توضيحي - 5 دقائق', textDirection: TextDirection.rtl),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => controller.watchTutorial('getting-started'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.local_shipping, color: AppTheme.primaryColor),
                title: const Text('كيفية قبول الشحنات', textDirection: TextDirection.rtl),
                subtitle: const Text('دليل مفصل مع الصور', textDirection: TextDirection.rtl),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => controller.openGuide('accepting-loads'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.monetization_on, color: AppTheme.primaryColor),
                title: const Text('نظام الدفع والأرباح', textDirection: TextDirection.rtl),
                subtitle: const Text('شرح تفصيلي لنظام الدفع', textDirection: TextDirection.rtl),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => controller.openGuide('payment-system'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.settings, color: AppTheme.primaryColor),
                title: const Text('إعداد الملف الشخصي', textDirection: TextDirection.rtl),
                subtitle: const Text('تحسين ملفك لزيادة الفرص', textDirection: TextDirection.rtl),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => controller.openGuide('profile-setup'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showSearchDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('البحث في المساعدة', textDirection: TextDirection.rtl),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'ابحث عن موضوع...',
            hintTextDirection: TextDirection.rtl,
            prefixIcon: Icon(Icons.search),
          ),
          textDirection: TextDirection.rtl,
          onChanged: controller.searchHelp,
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
}