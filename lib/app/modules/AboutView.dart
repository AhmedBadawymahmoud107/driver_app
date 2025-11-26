import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/AboutController.dart';
import '../theme/app_theme.dart';


class AboutView extends GetView<AboutController> {
  const AboutView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(AboutController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'حول التطبيق',
          textDirection: TextDirection.rtl,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildAppInfo(),
            const SizedBox(height: 24),
            _buildFeatures(),
            const SizedBox(height: 24),
            _buildLegalSection(),
            const SizedBox(height: 24),
            _buildCompanyInfo(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAppInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_shipping,
                size: 48,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'تطبيق الشحن والنقل',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 8),
            Text(
              'منصة شاملة لربط السائقين بأصحاب البضائع',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'نحن نوفر حلولاً متقدمة لصناعة النقل والشحن، مما يتيح للسائقين العثور على فرص عمل مناسبة وللعملاء الحصول على خدمات نقل موثوقة وآمنة.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatures() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'مميزات التطبيق',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),

            _buildFeatureItem(
              Icons.search,
              'البحث عن الشحنات',
              'تصفح وفلترة الشحنات المتاحة حسب الموقع والنوع',
            ),
            _buildFeatureItem(
              Icons.gavel,
              'نظام العروض',
              'تقديم عروض تنافسية على الشحنات المناسبة',
            ),
            _buildFeatureItem(
              Icons.route,
              'تتبع الرحلات',
              'متابعة الرحلات في الوقت الفعلي مع نظام GPS',
            ),
            _buildFeatureItem(
              Icons.monetization_on,
              'إدارة الأرباح',
              'تتبع الأرباح والمدفوعات بطريقة مفصلة وآمنة',
            ),
            _buildFeatureItem(
              Icons.verified_user,
              'التوثيق والأمان',
              'نظام توثيق شامل لضمان الأمان والجودة',
            ),
            _buildFeatureItem(
              Icons.support_agent,
              'دعم العملاء',
              'فريق دعم متاح على مدار الساعة لمساعدتك',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الشروط والأحكام',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),

            _buildLegalItem(
              'شروط الاستخدام',
              'اطلع على شروط وأحكام استخدام التطبيق',
                  () => controller.openTermsOfService(),
            ),
            _buildLegalItem(
              'سياسة الخصوصية',
              'تعرف على كيفية حماية بياناتك الشخصية',
                  () => controller.openPrivacyPolicy(),
            ),
            _buildLegalItem(
              'اتفاقية السائق',
              'اطلع على الاتفاقية الخاصة بالسائقين',
                  () => controller.openDriverAgreement(),
            ),
            _buildLegalItem(
              'التراخيص والموافقات',
              'معلومات حول التراخيص المستخدمة في التطبيق',
                  () => controller.openLicenses(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalItem(String title, String description, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildCompanyInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'معلومات الشركة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),

            _buildInfoRow('اسم الشركة:', 'شركة النقل والشحن المتقدم'),
            _buildInfoRow('السجل التجاري:', '1234567890'),
            _buildInfoRow('الرقم الضريبي:', '987654321000003'),
            _buildInfoRow('العنوان:', 'الرياض، المملكة العربية السعودية'),
            _buildInfoRow('الهاتف:', '920001234'),
            _buildInfoRow('البريد الإلكتروني:', 'info@freightapp.com'),
            _buildInfoRow('الموقع الإلكتروني:', 'www.freightapp.com'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

}