import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/SettingsController.dart';
import '../theme/app_theme.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(SettingsController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'الإعدادات',
          textDirection: TextDirection.rtl,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection('إعدادات الإشعارات', [
              _buildSwitchTile(
                'إشعارات الشحنات الجديدة',
                'تلقي إشعار عند توفر شحنات جديدة',
                Icons.local_shipping,
                    () => controller.newLoadsNotifications,
                    (value) => controller.setNewLoadsNotifications(value),
              ),
              _buildSwitchTile(
                'إشعارات حالة العروض',
                'تلقي إشعار عند تحديث حالة عروضك',
                Icons.gavel,
                    () => controller.bidStatusNotifications,
                    (value) => controller.setBidStatusNotifications(value),
              ),
              _buildSwitchTile(
                'إشعارات الرحلات',
                'تلقي إشعارات حول رحلاتك النشطة',
                Icons.route,
                    () => controller.tripNotifications,
                    (value) => controller.setTripNotifications(value),
              ),
              _buildSwitchTile(
                'إشعارات الرسائل',
                'تلقي إشعار عند وصول رسائل جديدة',
                Icons.message,
                    () => controller.messageNotifications,
                    (value) => controller.setMessageNotifications(value),
              ),
            ]),

            const SizedBox(height: 24),

            _buildSection('إعدادات التطبيق', [
              _buildLanguageTile(),
              _buildThemeTile(),
              _buildMapProviderTile(),
              _buildOfflineModeTile(),
            ]),

            const SizedBox(height: 24),

            _buildSection('إعدادات الموقع', [
              _buildSwitchTile(
                'تتبع الموقع',
                'السماح بتتبع موقعك أثناء الرحلات',
                Icons.location_on,
                    () => controller.locationTracking,
                    (value) => controller.setLocationTracking(value),
              ),
              _buildSwitchTile(
                'مشاركة الموقع مع العملاء',
                'مشاركة موقعك مع العملاء أثناء التوصيل',
                Icons.share_location,
                    () => controller.shareLocationWithCustomers,
                    (value) => controller.setShareLocationWithCustomers(value),
              ),
              _buildLocationAccuracyTile(),
            ]),

            const SizedBox(height: 24),

            _buildSection('إعدادات الأمان', [
              _buildListTile(
                'تغيير كلمة المرور',
                'تحديث كلمة مرور حسابك',
                Icons.lock,
                    () => Get.toNamed('/change-password'),
              ),
              _buildSwitchTile(
                'المصادقة البيومترية',
                'استخدام البصمة أو الوجه لتسجيل الدخول',
                Icons.fingerprint,
                    () => controller.biometricAuth,
                    (value) => controller.setBiometricAuth(value),
              ),
              _buildSwitchTile(
                'تسجيل الدخول التلقائي',
                'البقاء مسجل الدخول تلقائياً',
                Icons.login,
                    () => controller.autoLogin,
                    (value) => controller.setAutoLogin(value),
              ),
            ]),

            const SizedBox(height: 24),

            _buildSection('إعدادات البيانات', [
              _buildListTile(
                'مسح البيانات المؤقتة',
                'حذف الملفات المؤقتة لتوفير مساحة',
                Icons.cleaning_services,
                controller.clearCache,
              ),
              _buildSwitchTile(
                'حفظ البيانات دون اتصال',
                'حفظ البيانات المهمة للوصول إليها دون إنترنت',
                Icons.offline_bolt,
                    () => controller.offlineDataSaving,
                    (value) => controller.setOfflineDataSaving(value),
              ),
              _buildListTile(
                'تصدير البيانات',
                'تصدير بياناتك الشخصية',
                Icons.file_download,
                controller.exportData,
              ),
            ]),

            const SizedBox(height: 24),



            const SizedBox(height: 32),

            _buildDangerZone(),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
      String title,
      String subtitle,
      IconData icon,
      RxBool Function() getValue,
      Function(bool) onChanged,
      ) {
    return Obx(() => SwitchListTile(
      title: Text(title, textDirection: TextDirection.rtl),
      subtitle: Text(subtitle, textDirection: TextDirection.rtl),
      secondary: Icon(icon, color: AppTheme.primaryColor),
      value: getValue().value,
      onChanged: onChanged,
    ));
  }

  Widget _buildListTile(
      String title,
      String subtitle,
      IconData icon,
      VoidCallback onTap,
      ) {
    return ListTile(
      title: Text(title, textDirection: TextDirection.rtl),
      subtitle: Text(subtitle, textDirection: TextDirection.rtl),
      leading: Icon(icon, color: AppTheme.primaryColor),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile(String title, String value) {
    return ListTile(
      title: Text(title, textDirection: TextDirection.rtl),
      trailing: Text(
        value,
        style: TextStyle(color: Colors.grey[600]),
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildLanguageTile() {
    return Obx(() => ListTile(
      title: const Text('اللغة', textDirection: TextDirection.rtl),
      subtitle: Text(
        controller.selectedLanguage.value == 'ar' ? 'العربية' : 'English',
        textDirection: TextDirection.rtl,
      ),
      leading: Icon(Icons.language, color: AppTheme.primaryColor),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: _showLanguageDialog,
    ));
  }

  Widget _buildThemeTile() {
    return Obx(() => ListTile(
      title: const Text('المظهر', textDirection: TextDirection.rtl),
      subtitle: Text(
        _getThemeDisplayName(controller.selectedTheme.value),
        textDirection: TextDirection.rtl,
      ),
      leading: Icon(Icons.palette, color: AppTheme.primaryColor),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: _showThemeDialog,
    ));
  }

  Widget _buildMapProviderTile() {
    return Obx(() => ListTile(
      title: const Text('مزود الخرائط', textDirection: TextDirection.rtl),
      subtitle: Text(
        controller.selectedMapProvider.value,
        textDirection: TextDirection.rtl,
      ),
      leading: Icon(Icons.map, color: AppTheme.primaryColor),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: _showMapProviderDialog,
    ));
  }

  Widget _buildOfflineModeTile() {
    return Obx(() => SwitchListTile(
      title: const Text('الوضع دون اتصال', textDirection: TextDirection.rtl),
      subtitle: const Text(
        'السماح بالعمل بدون اتصال بالإنترنت',
        textDirection: TextDirection.rtl,
      ),
      secondary: Icon(Icons.offline_bolt, color: AppTheme.primaryColor),
      value: controller.offlineMode.value,
      onChanged: controller.setOfflineMode,
    ));
  }

  Widget _buildLocationAccuracyTile() {
    return Obx(() => ListTile(
      title: const Text('دقة الموقع', textDirection: TextDirection.rtl),
      subtitle: Text(
        _getLocationAccuracyDisplayName(controller.locationAccuracy.value),
        textDirection: TextDirection.rtl,
      ),
      leading: Icon(Icons.gps_fixed, color: AppTheme.primaryColor),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: _showLocationAccuracyDialog,
    ));
  }

  Widget _buildDangerZone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المنطقة الخطيرة',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('حذف الحساب', textDirection: TextDirection.rtl),
                subtitle: const Text(
                  'حذف حسابك وجميع بياناتك نهائياً',
                  textDirection: TextDirection.rtl,
                ),
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _showDeleteAccountDialog,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLanguageDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('اختر اللغة', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('العربية', textDirection: TextDirection.rtl),
              value: 'ar',
              groupValue: controller.selectedLanguage.value,
              onChanged: (value) {
                controller.setLanguage(value!);
                Get.back();
              },
            ),
            RadioListTile<String>(
              title: const Text('English', textDirection: TextDirection.rtl),
              value: 'en',
              groupValue: controller.selectedLanguage.value,
              onChanged: (value) {
                controller.setLanguage(value!);
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('اختر المظهر', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('فاتح', textDirection: TextDirection.rtl),
              value: 'light',
              groupValue: controller.selectedTheme.value,
              onChanged: (value) {
                controller.setTheme(value!);
                Get.back();
              },
            ),
            RadioListTile<String>(
              title: const Text('داكن', textDirection: TextDirection.rtl),
              value: 'dark',
              groupValue: controller.selectedTheme.value,
              onChanged: (value) {
                controller.setTheme(value!);
                Get.back();
              },
            ),
            RadioListTile<String>(
              title: const Text('تلقائي', textDirection: TextDirection.rtl),
              value: 'system',
              groupValue: controller.selectedTheme.value,
              onChanged: (value) {
                controller.setTheme(value!);
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMapProviderDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('اختر مزود الخرائط', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            'Google Maps',
            'Apple Maps',
            'OpenStreetMap'
          ].map((provider) => RadioListTile<String>(
            title: Text(provider, textDirection: TextDirection.rtl),
            value: provider,
            groupValue: controller.selectedMapProvider.value,
            onChanged: (value) {
              controller.setMapProvider(value!);
              Get.back();
            },
          )).toList(),
        ),
      ),
    );
  }

  void _showLocationAccuracyDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('اختر دقة الموقع', textDirection: TextDirection.rtl),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            'high',
            'medium',
            'low'
          ].map((accuracy) => RadioListTile<String>(
            title: Text(
              _getLocationAccuracyDisplayName(accuracy),
              textDirection: TextDirection.rtl,
            ),
            value: accuracy,
            groupValue: controller.locationAccuracy.value,
            onChanged: (value) {
              controller.setLocationAccuracy(value!);
              Get.back();
            },
          )).toList(),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('حذف الحساب', textDirection: TextDirection.rtl),
        content: const Text(
          'تحذير: هذا الإجراء لا يمكن التراجع عنه. سيتم حذف جميع بياناتك نهائياً.\n\nهل أنت متأكد من أنك تريد حذف حسابك؟',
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
              controller.deleteAccount();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف الحساب', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  String _getThemeDisplayName(String theme) {
    switch (theme) {
      case 'light':
        return 'فاتح';
      case 'dark':
        return 'داكن';
      case 'system':
        return 'تلقائي';
      default:
        return theme;
    }
  }

  String _getLocationAccuracyDisplayName(String accuracy) {
    switch (accuracy) {
      case 'high':
        return 'عالية';
      case 'medium':
        return 'متوسطة';
      case 'low':
        return 'منخفضة';
      default:
        return accuracy;
    }
  }
}