import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../controllers/EditProfileController.dart';
import '../theme/app_theme.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return _buildBody();
      }),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'تعديل الملف الشخصي',
        textDirection: TextDirection.rtl,
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: controller.goBack,
      ),
      actions: [
        Obx(() => controller.hasChanges.value
            ? TextButton(
          onPressed: controller.isSaving.value ? null : controller.saveProfile,
          child: controller.isSaving.value
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
              : const Text(
            'حفظ',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textDirection: TextDirection.rtl,
          ),
        )
            : const SizedBox.shrink()),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileImageSection(),
            const SizedBox(height: 24),
            _buildPersonalInfoCard(),
            const SizedBox(height: 16),
            _buildContactInfoCard(),
            const SizedBox(height: 16),
            _buildLicenseInfoCard(),
            const SizedBox(height: 24),
            _buildSaveButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImageSection() {
    return Center(
      child: Stack(
        children: [
          Obx(() => CircleAvatar(
            radius: 60,
            backgroundColor: AppTheme.neutralGray,
            backgroundImage: controller.profileImage.value != null
                ? FileImage(controller.profileImage.value!)
                : null,
            child: controller.profileImage.value == null
                ? Icon(
              Icons.person,
              size: 60,
              color: AppTheme.primaryColor,
            )
                : null,
          )),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.secondaryColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: controller.pickProfileImage,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('المعلومات الشخصية', Icons.person),
            const SizedBox(height: 16),

            _buildTextField(
              controller: controller.nameController,
              label: 'الاسم الكامل',
              icon: Icons.person_outline,
              validator: controller.validateName,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: controller.emailController,
              label: 'البريد الإلكتروني',
              icon: Icons.email_outlined,
              enabled: false, // Email should not be editable
            ),
            const SizedBox(height: 16),

            _buildGenderDropdown(),
            const SizedBox(height: 16),

            _buildDateField(
              controller: controller.dateOfBirthController,
              label: 'تاريخ الميلاد',
              icon: Icons.calendar_today,
              onTap: controller.pickDateOfBirth,
            ),
            const SizedBox(height: 16),

            _buildCountryDropdown(),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('معلومات الاتصال والعنوان', Icons.location_on),
            const SizedBox(height: 16),

            _buildTextField(
              controller: controller.phoneController,
              label: 'رقم الهاتف',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: controller.validatePhone,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: controller.addressController,
              label: 'العنوان',
              icon: Icons.home_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: controller.cityController,
                    label: 'المدينة',
                    icon: Icons.location_city,
                    validator: controller.validateCity,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: controller.stateController,
                    label: 'المحافظة/الولاية',
                    icon: Icons.map_outlined,
                    validator: controller.validateState,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: controller.postalCodeController,
              label: 'الرمز البريدي',
              icon: Icons.local_post_office_outlined,
              keyboardType: TextInputType.number,
              validator: controller.validatePostalCode,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLicenseInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('معلومات رخصة القيادة', Icons.credit_card),
            const SizedBox(height: 16),

            _buildTextField(
              controller: controller.licenseNumberController,
              label: 'رقم رخصة القيادة',
              icon: Icons.confirmation_number_outlined,
              validator: controller.validateLicenseNumber,
            ),
            const SizedBox(height: 16),

            _buildDateField(
              controller: controller.licenseExpiryController,
              label: 'تاريخ انتهاء الرخصة',
              icon: Icons.event_outlined,
              onTap: controller.pickLicenseExpiry,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.primaryColor,
          size: 24,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: enabled,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        enabled: enabled,
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: const Icon(Icons.keyboard_arrow_down),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Obx(() => DropdownButtonFormField<String>(
      value: controller.selectedGender.value.isNotEmpty
          ? controller.selectedGender.value
          : null,
      decoration: const InputDecoration(
        labelText: 'الجنس',
        prefixIcon: Icon(Icons.wc),
      ),
      items: controller.genderOptions.map((gender) {
        return DropdownMenuItem<String>(
          value: gender,
          child: Text(
            gender,
            textDirection: TextDirection.rtl,
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          controller.selectedGender.value = value;
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى اختيار الجنس';
        }
        return null;
      },
    ));
  }

  Widget _buildCountryDropdown() {
    return Obx(() => DropdownButtonFormField<String>(
      value: controller.selectedCountry.value.isNotEmpty
          ? controller.selectedCountry.value
          : null,
      decoration: const InputDecoration(
        labelText: 'البلد',
        prefixIcon: Icon(Icons.flag),
      ),
      items: controller.countryOptions.map((country) {
        return DropdownMenuItem<String>(
          value: country,
          child: Text(
            country,
            textDirection: TextDirection.rtl,
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          controller.selectedCountry.value = value;
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى اختيار البلد';
        }
        return null;
      },
    ));
  }

  Widget _buildSaveButton() {
    return Obx(() => SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: controller.isSaving.value ? null : controller.saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: controller.isSaving.value
            ? const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 12),
            Text(
              'جاري الحفظ...',
              style: TextStyle(fontSize: 16),
              textDirection: TextDirection.rtl,
            ),
          ],
        )
            : const Text(
          'حفظ التغييرات',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          textDirection: TextDirection.rtl,
        ),
      ),
    ));
  }
}