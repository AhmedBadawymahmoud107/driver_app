import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/ContactController.dart';
import '../theme/app_theme.dart';


class ContactView extends GetView<ContactController> {
  const ContactView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(ContactController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'اتصل بنا',
          textDirection: TextDirection.rtl,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildContactInfo(),
            const SizedBox(height: 24),
            _buildContactForm(),
            const SizedBox(height: 24),
            _buildSocialMedia(),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'معلومات التواصل',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),

            _buildContactItem(
              Icons.phone,
              'رقم الهاتف',
              '920001234',
                  () => controller.makePhoneCall('920001234'),
            ),
            const SizedBox(height: 12),

            _buildContactItem(
              Icons.email,
              'البريد الإلكتروني',
              'support@freightapp.com',
                  () => controller.sendEmail('support@freightapp.com'),
            ),
            const SizedBox(height: 12),

            _buildContactItem(
              Icons.location_on,
              'العنوان',
              'الرياض، المملكة العربية السعودية',
                  () => controller.openMap(),
            ),
            const SizedBox(height: 12),

            _buildContactItem(
              Icons.access_time,
              'ساعات العمل',
              'الأحد - الخميس: 8:00 ص - 10:00 م\nالجمعة - السبت: 10:00 ص - 8:00 م',
              null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String title, String content, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 24),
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
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
        ],
      ),
    );
  }

  Widget _buildContactForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أرسل لنا رسالة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: controller.selectedSubject.value.isNotEmpty
                    ? controller.selectedSubject.value
                    : null,
                decoration: const InputDecoration(
                  labelText: 'موضوع الرسالة',
                  prefixIcon: Icon(Icons.subject),
                ),
                items: controller.subjects.map((subject) {
                  return DropdownMenuItem<String>(
                    value: subject,
                    child: Text(subject, textDirection: TextDirection.rtl),
                  );
                }).toList(),
                onChanged: controller.setSubject,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى اختيار موضوع الرسالة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: controller.nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  prefixIcon: Icon(Icons.person),
                ),
                textDirection: TextDirection.rtl,
                validator: controller.validateName,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: controller.emailController,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: controller.validateEmail,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: controller.phoneController,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف (اختياري)',
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: controller.messageController,
                decoration: const InputDecoration(
                  labelText: 'الرسالة',
                  prefixIcon: Icon(Icons.message),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                textDirection: TextDirection.rtl,
                validator: controller.validateMessage,
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value ? null : controller.sendMessage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : const Text(
                    'إرسال الرسالة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    textDirection: TextDirection.rtl,
                  ),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialMedia() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تابعنا على وسائل التواصل',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSocialButton(
                  'تويتر',
                  Icons.alternate_email,
                  Colors.blue,
                      () => controller.openSocialMedia('twitter'),
                ),
                _buildSocialButton(
                  'إنستغرام',
                  Icons.camera_alt,
                  Colors.purple,
                      () => controller.openSocialMedia('instagram'),
                ),
                _buildSocialButton(
                  'فيسبوك',
                  Icons.facebook,
                  Colors.blue[800]!,
                      () => controller.openSocialMedia('facebook'),
                ),
                _buildSocialButton(
                  'لينكد إن',
                  Icons.business,
                  Colors.blue[700]!,
                      () => controller.openSocialMedia('linkedin'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, color: color),
            onPressed: onTap,
            iconSize: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }
}