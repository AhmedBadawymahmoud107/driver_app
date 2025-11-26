import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../controllers/RegisterController.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RegisterController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'إنشاء حساب سائق',
          style: theme.appBarTheme.titleTextStyle,
          textDirection: TextDirection.rtl,
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: theme.appBarTheme.elevation,
        foregroundColor: theme.appBarTheme.foregroundColor,
        centerTitle: theme.appBarTheme.centerTitle,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(theme),

                const SizedBox(height: 30),

                // Personal Information Section
                _buildSectionTitle('المعلومات الشخصية', theme),
                const SizedBox(height: 16),
                _buildPersonalInfoFields(controller, theme),

                const SizedBox(height: 30),

                // Contact Information Section
                _buildSectionTitle('معلومات الاتصال', theme),
                const SizedBox(height: 16),
                _buildContactInfoFields(controller, theme),

                const SizedBox(height: 30),

                // License Information Section
                _buildSectionTitle('معلومات الرخصة', theme),
                const SizedBox(height: 16),
                _buildLicenseInfoFields(controller, theme),

                const SizedBox(height: 30),

                // Identity Documents Section
                _buildSectionTitle('وثائق الهوية', theme),
                const SizedBox(height: 16),
                _buildIdentityDocumentsFields(controller, theme),

                const SizedBox(height: 30),

                // License Documents Section
                _buildSectionTitle('وثائق رخصة القيادة', theme),
                const SizedBox(height: 16),
                _buildLicenseDocumentsFields(controller, theme),

                const SizedBox(height: 30),

                // Account Security Section
                _buildSectionTitle('أمان الحساب', theme),
                const SizedBox(height: 16),
                _buildSecurityFields(controller, theme),

                const SizedBox(height: 30),

                // Terms and Register Button
                _buildTermsAndRegister(controller, theme),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.secondary,
                theme.colorScheme.secondary.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.secondary.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.person_add,
            size: 50,
            color: theme.colorScheme.onSecondary,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          'انضم إلى فريق السائقين',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onBackground,
          ),
          textDirection: TextDirection.rtl,
        ),

        const SizedBox(height: 8),

        Text(
          'املأ البيانات التالية لإنشاء حساب سائق جديد',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onBackground,
      ),
      textDirection: TextDirection.rtl,
    );
  }

  Widget _buildPersonalInfoFields(
    RegisterController controller,
    ThemeData theme,
  ) {
    return Column(
      children: [
        // Full Name
        _buildTextField(
          controller: controller.nameController,
          labelText: 'الاسم الكامل',
          hintText: 'أدخل اسمك الكامل',
          prefixIcon: Icons.person,
          validator: controller.validateName,
          theme: theme,
        ),

        const SizedBox(height: 16),

        // Gender Selection
        _buildGenderSelection(controller, theme),

        const SizedBox(height: 16),

        // Date of Birth
        _buildDateField(
          controller: controller.dateOfBirthController,
          labelText: 'تاريخ الميلاد',
          hintText: 'اختر تاريخ الميلاد',
          onTap: controller.pickDateOfBirth,
          theme: theme,
        ),
      ],
    );
  }

  Widget _buildContactInfoFields(
    RegisterController controller,
    ThemeData theme,
  ) {
    return Column(
      children: [
        // Email
        _buildTextField(
          controller: controller.emailController,
          labelText: 'البريد الإلكتروني',
          hintText: 'example@email.com',
          prefixIcon: Icons.email,
          validator: controller.validateEmail,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          theme: theme,
        ),

        const SizedBox(height: 16),

        // Phone
        _buildTextField(
          controller: controller.phoneController,
          labelText: 'رقم الهاتف',
          hintText: '+966501234567',
          prefixIcon: Icons.phone,
          validator: controller.validatePhone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          theme: theme,
        ),

        const SizedBox(height: 16),

        // Address
        _buildTextField(
          controller: controller.addressController,
          labelText: 'العنوان (اختياري)',
          hintText: 'أدخل عنوانك التفصيلي',
          prefixIcon: Icons.home,
          maxLines: 2,
          theme: theme,
        ),

        const SizedBox(height: 16),

        // City and State Row
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: controller.cityController,
                labelText: 'المدينة',
                hintText: 'الرياض',
                prefixIcon: Icons.location_city,
                validator: controller.validateCity,
                theme: theme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: controller.stateController,
                labelText: 'المحافظة/الولاية',
                hintText: 'الرياض',
                prefixIcon: Icons.map,
                validator: controller.validateState,
                theme: theme,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Country and Postal Code Row
        Row(
          children: [
            Expanded(child: _buildCountryDropdown(controller, theme)),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: controller.postalCodeController,
                labelText: 'الرمز البريدي',
                hintText: '12345',
                prefixIcon: Icons.markunread_mailbox,
                validator: controller.validatePostalCode,
                keyboardType: TextInputType.number,
                theme: theme,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLicenseInfoFields(
    RegisterController controller,
    ThemeData theme,
  ) {
    return Column(
      children: [
        // License Number
        _buildTextField(
          controller: controller.licenseController,
          labelText: 'رقم رخصة القيادة',
          hintText: 'أدخل رقم رخصة القيادة',
          prefixIcon: Icons.badge,
          validator: controller.validateLicense,
          theme: theme,
        ),

        const SizedBox(height: 16),

        // License Expiry Date
        _buildLicenseExpiryField(controller, theme),
      ],
    );
  }

  Widget _buildIdentityDocumentsFields(
    RegisterController controller,
    ThemeData theme,
  ) {
    return Column(
      children: [
        // Identity Card Front
        Obx(
          () => _buildImagePicker(
            label: 'صورة بطاقة الهوية - الوجه الأمامي',
            onTap: () => controller.pickImage('id_front'),
            imagePath: controller.idFrontImage.value,
            theme: theme,
            onRemove: () => controller.removeImage('id_front'),
          ),
        ),

        const SizedBox(height: 16),

        // Identity Card Back
        Obx(
          () => _buildImagePicker(
            label: 'صورة بطاقة الهوية - الوجه الخلفي',
            onTap: () => controller.pickImage('id_back'),
            imagePath: controller.idBackImage.value,
            theme: theme,
            onRemove: () => controller.removeImage('id_back'),
          ),
        ),
      ],
    );
  }

  Widget _buildLicenseDocumentsFields(
    RegisterController controller,
    ThemeData theme,
  ) {
    return Column(
      children: [
        // Driver License Front
        Obx(
          () => _buildImagePicker(
            label: 'صورة رخصة القيادة - الوجه الأمامي',
            onTap: () => controller.pickImage('license_front'),
            imagePath: controller.licenseFrontImage.value,
            theme: theme,
            onRemove: () => controller.removeImage('license_front'),
          ),
        ),

        const SizedBox(height: 16),

        // Driver License Back
        Obx(
          () => _buildImagePicker(
            label: 'صورة رخصة القيادة - الوجه الخلفي',
            onTap: () => controller.pickImage('license_back'),
            imagePath: controller.licenseBackImage.value,
            theme: theme,
            onRemove: () => controller.removeImage('license_back'),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker({
    required String label,
    required VoidCallback onTap,
    required String? imagePath,
    required ThemeData theme,
    VoidCallback? onRemove,
  }) {
    final isLocalFile = imagePath != null && !imagePath.startsWith('http');

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: imagePath != null
              ? theme.colorScheme.secondary
              : theme.colorScheme.outline,
          width: imagePath != null ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: imagePath != null
            ? theme.colorScheme.secondary.withOpacity(0.05)
            : theme.colorScheme.surface,
      ),
      child: Column(
        children: [
          // Image preview or picker button
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: imagePath != null
                  ? Column(
                      children: [
                        // Image preview
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: isLocalFile
                              ? Image.file(
                                  File(imagePath),
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 150,
                                      color: Colors.grey[200],
                                      child: Icon(
                                        Icons.error_outline,
                                        size: 48,
                                        color: Colors.grey[400],
                                      ),
                                    );
                                  },
                                )
                              : Image.network(
                                  imagePath,
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 150,
                                      color: Colors.grey[200],
                                      child: Icon(
                                        Icons.error_outline,
                                        size: 48,
                                        color: Colors.grey[400],
                                      ),
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: theme.colorScheme.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isLocalFile
                                  ? 'تم اختيار الصورة'
                                  : 'تم رفع الصورة',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.secondary,
                                fontWeight: FontWeight.w500,
                              ),
                              textDirection: TextDirection.rtl,
                            ),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            color: theme.colorScheme.secondary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                        Icon(
                          Icons.add_photo_alternate,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
            ),
          ),
          // Remove/Change button
          if (imagePath != null && onRemove != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                  ),
                ),
              ),
              child: TextButton.icon(
                onPressed: onRemove,
                icon: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                  size: 18,
                ),
                label: Text(
                  'حذف أو تغيير الصورة',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSecurityFields(RegisterController controller, ThemeData theme) {
    return Column(
      children: [
        // Password
        Obx(
          () => _buildTextField(
            controller: controller.passwordController,
            labelText: 'كلمة المرور',
            hintText: '••••••••',
            prefixIcon: Icons.lock,
            validator: controller.validatePassword,
            obscureText: controller.isPasswordHidden.value,
            suffixIcon: IconButton(
              icon: Icon(
                controller.isPasswordHidden.value
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onPressed: controller.togglePasswordVisibility,
            ),
            theme: theme,
          ),
        ),

        const SizedBox(height: 16),

        // Confirm Password
        Obx(
          () => _buildTextField(
            controller: controller.confirmPasswordController,
            labelText: 'تأكيد كلمة المرور',
            hintText: '••••••••',
            prefixIcon: Icons.lock_outline,
            validator: controller.validateConfirmPassword,
            obscureText: controller.isConfirmPasswordHidden.value,
            suffixIcon: IconButton(
              icon: Icon(
                controller.isConfirmPasswordHidden.value
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onPressed: controller.toggleConfirmPasswordVisibility,
            ),
            theme: theme,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required IconData prefixIcon,
    required ThemeData theme,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    int maxLines = 1,
    TextDirection? textDirection,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: maxLines,
      textDirection: textDirection ?? TextDirection.rtl,
      onTap: onTap,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, color: theme.colorScheme.secondary),
        suffixIcon: suffixIcon,
      ),
    );
  }

  Widget _buildGenderSelection(RegisterController controller, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الجنس',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textDirection: TextDirection.rtl,
        ),
        const SizedBox(height: 8),
        Obx(
          () => Row(
            children: controller.genderOptions.map((gender) {
              return Expanded(
                child: RadioListTile<String>(
                  title: Text(
                    gender,
                    style: theme.textTheme.bodyMedium,
                    textDirection: TextDirection.rtl,
                  ),
                  value: gender,
                  groupValue: controller.selectedGender.value,
                  onChanged: (value) => controller.selectGender(value!),
                  activeColor: theme.colorScheme.secondary,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return _buildTextField(
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      prefixIcon: Icons.calendar_today,
      readOnly: true,
      onTap: onTap,
      theme: theme,
    );
  }

  Widget _buildCountryDropdown(RegisterController controller, ThemeData theme) {
    return Obx(
      () => DropdownButtonFormField<String>(
        value: controller.selectedCountry.value,
        decoration: InputDecoration(
          labelText: 'البلد',
          prefixIcon: Icon(Icons.flag, color: theme.colorScheme.secondary),
        ),
        items: controller.countryOptions.map((String country) {
          return DropdownMenuItem<String>(
            value: country,
            child: Text(
              country,
              style: theme.textTheme.bodyMedium,
              textDirection: TextDirection.rtl,
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          if (newValue != null) {
            controller.selectCountry(newValue);
          }
        },
      ),
    );
  }

  Widget _buildLicenseExpiryField(
    RegisterController controller,
    ThemeData theme,
  ) {
    return GestureDetector(
      onTap: controller.pickLicenseExpiryDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
          color: theme.inputDecorationTheme.fillColor,
        ),
        child: Row(
          children: [
            Icon(Icons.event_available, color: theme.colorScheme.secondary),
            const SizedBox(width: 12),
            Expanded(
              child: Obx(
                () => Text(
                  controller.selectedLicenseExpiry.value.isEmpty
                      ? 'تاريخ انتهاء الرخصة'
                      : controller.selectedLicenseExpiry.value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: controller.selectedLicenseExpiry.value.isEmpty
                        ? theme.inputDecorationTheme.hintStyle?.color
                        : theme.colorScheme.onSurface,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsAndRegister(
    RegisterController controller,
    ThemeData theme,
  ) {
    return Column(
      children: [
        // Terms Checkbox
        Obx(
          () => Row(
            children: [
              Checkbox(
                value: controller.acceptTerms.value,
                onChanged: controller.toggleAcceptTerms,
                activeColor: theme.colorScheme.secondary,
              ),
              Expanded(
                child: GestureDetector(
                  onTap: controller.showTermsAndConditions,
                  child: RichText(
                    text: TextSpan(
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      children: [
                        const TextSpan(text: 'أوافق على '),
                        TextSpan(
                          text: 'الشروط والأحكام',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Register Button
        Obx(
          () => SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: controller.isLoading.value
                  ? null
                  : controller.register,
              style: theme.elevatedButtonTheme.style?.copyWith(
                backgroundColor: WidgetStateProperty.all(
                  theme.colorScheme.secondary,
                ),
              ),
              child: controller.isLoading.value
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.onSecondary,
                        ),
                      ),
                    )
                  : Text(
                      'إنشاء حساب سائق',
                      style: theme.elevatedButtonTheme.style?.textStyle
                          ?.resolve({})
                          ?.copyWith(color: theme.colorScheme.onSecondary),
                      textDirection: TextDirection.rtl,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
