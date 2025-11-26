import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/AddVehicleController.dart';
import '../models/vehicle_model.dart';

class AddVehicleView extends GetView<AddVehicleController> {
  const AddVehicleView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text(
          'إضافة مركبة جديدة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Obx(() {
          if (controller.isLoadingTypes.value) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('جاري تحميل البيانات...'),
                ],
              ),
            );
          }

          return Form(
            key: controller.formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('معلومات المركبة الأساسية', theme),
                  const SizedBox(height: 16),
                  _buildVehicleNumberField(theme),
                  const SizedBox(height: 16),
                  _buildVehicleTypeDropdown(theme),
                  const SizedBox(height: 16),
                  _buildMakeSelector(theme),
                  const SizedBox(height: 16),
                  _buildModelSelector(theme),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildYearField(theme)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildColorField(theme)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  _buildSectionHeader('المواصفات التقنية', theme),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildLoadCapacityField(theme)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildFuelTypeSelector(theme)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  _buildSectionHeader('تواريخ انتهاء الصلاحية', theme),
                  const SizedBox(height: 16),
                  _buildRegistrationExpiryField(theme),
                  const SizedBox(height: 16),
                  _buildInsuranceExpiryField(theme),
                  const SizedBox(height: 24),

                  _buildSectionHeader('إعدادات إضافية', theme),
                  const SizedBox(height: 16),
                  _buildActiveSwitch(theme),
                  const SizedBox(height: 16),
                  _buildNotesField(theme),
                  const SizedBox(height: 24),

                  _buildSectionHeader('صور رخصة المركبة', theme),
                  const SizedBox(height: 12),
                  _buildLicenseImagesSection(theme),
                  const SizedBox(height: 32),

                  _buildSubmitButton(theme),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLicenseImagesSection(ThemeData theme) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildLicenseCard(
                  theme,
                  title: 'الوجه الأمامي',
                  url: controller.licenseFrontUrl.value,
                  onTap: () => controller.pickLicenseImage(isFront: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLicenseCard(
                  theme,
                  title: 'الوجه الخلفي',
                  url: controller.licenseBackUrl.value,
                  onTap: () => controller.pickLicenseImage(isFront: false),
                ),
              ),
            ],
          ),
          if (controller.isUploadingLicense.value)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'جاري رفع الصورة...',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'مطلوب رفع صورة الرخصة من الأمام والخلف لاعتماد المركبة',
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLicenseCard(
    ThemeData theme, {
    required String title,
    required String? url,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: url == null || url.isEmpty
                  ? Center(
                      child: Icon(
                        Icons.image_not_supported,
                        color: theme.colorScheme.onSurfaceVariant,
                        size: 32,
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(url, fit: BoxFit.cover),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onTap,
              icon: Icon(Icons.upload, color: theme.colorScheme.primary),
              label: Text(
                url == null || url.isEmpty ? 'رفع الصورة' : 'تغيير الصورة',
                style: TextStyle(color: theme.colorScheme.primary),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: theme.colorScheme.primary.withOpacity(0.5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildVehicleNumberField(ThemeData theme) {
    return TextFormField(
      controller: controller.vehicleNumberController,
      validator: controller.validateVehicleNumber,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
        color: theme.colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        labelText: 'رقم المركبة *',
        hintText: 'مثال: ABC-1234',
        prefixIcon: Icon(
          Icons.confirmation_number,
          color: theme.colorScheme.primary,
        ),
        labelStyle: TextStyle(color: theme.colorScheme.primary),
      ),
      textCapitalization: TextCapitalization.characters,
    );
  }

  Widget _buildVehicleTypeDropdown(ThemeData theme) {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'نوع المركبة *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<VehicleType>(
              value: controller.selectedVehicleType.value,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'اختر نوع المركبة',
              ),
              dropdownColor: theme.colorScheme.surface,
              isExpanded: true,
              items: controller.vehicleTypes.map((type) {
                return DropdownMenuItem<VehicleType>(
                  value: type,
                  child: Row(
                    children: [
                      Icon(
                        _getVehicleTypeIcon(type),
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        type.displayName,
                        style: TextStyle(color: theme.colorScheme.onSurface),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  controller.setVehicleType(value);
                }
              },
              validator: (value) {
                if (value == null) {
                  return 'يرجى اختيار نوع المركبة';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getVehicleTypeIcon(VehicleType type) {
    switch (type) {
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.van:
        return Icons.airport_shuttle;
      case VehicleType.pickup:
        return Icons.electric_car;
      case VehicleType.trailer:
        return Icons.rv_hookup;
      case VehicleType.container:
        return Icons.inventory_2;
    }
  }

  Widget _buildMakeSelector(ThemeData theme) {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'العلامة التجارية *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: controller.selectedMake.value.isEmpty
                  ? null
                  : controller.selectedMake.value,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'اختر العلامة التجارية',
              ),
              dropdownColor: theme.colorScheme.surface,
              isExpanded: true,
              items: controller.vehicleMakes.map((make) {
                return DropdownMenuItem<String>(
                  value: make['id'],
                  child: Row(
                    children: [
                      Icon(
                        Icons.business,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        make['name_ar'] ?? make['name'] ?? '',
                        style: TextStyle(color: theme.colorScheme.onSurface),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  controller.setMake(value);
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى اختيار العلامة التجارية';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModelSelector(ThemeData theme) {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outline),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الموديل *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: controller.selectedModel.value.isEmpty
                  ? null
                  : controller.selectedModel.value,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'اختر الموديل',
              ),
              dropdownColor: theme.colorScheme.surface,
              isExpanded: true,
              items: controller.availableModels.map((model) {
                return DropdownMenuItem<String>(
                  value: model['id'],
                  child: Row(
                    children: [
                      Icon(
                        Icons.car_rental,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        model['name_ar'] ?? model['name'] ?? '',
                        style: TextStyle(color: theme.colorScheme.onSurface),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: controller.selectedMake.value.isEmpty
                  ? null
                  : (value) {
                      if (value != null) {
                        controller.setModel(value);
                      }
                    },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى اختيار الموديل';
                }
                return null;
              },
            ),
            if (controller.selectedMake.value.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'يرجى اختيار العلامة التجارية أولاً',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildYearField(ThemeData theme) {
    return TextFormField(
      controller: controller.yearController,
      validator: controller.validateYear,
      keyboardType: TextInputType.number,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: 'سنة الصنع *',
        hintText: '2023',
        prefixIcon: Icon(
          Icons.calendar_today,
          color: theme.colorScheme.primary,
        ),
        labelStyle: TextStyle(color: theme.colorScheme.primary),
      ),
    );
  }

  Widget _buildColorField(ThemeData theme) {
    return TextFormField(
      controller: controller.colorController,
      validator: controller.validateColor,
      decoration: InputDecoration(
        labelText: 'اللون *',
        hintText: 'مثال: أبيض',
        prefixIcon: Icon(Icons.palette, color: theme.colorScheme.primary),
        labelStyle: TextStyle(color: theme.colorScheme.primary),
      ),
    );
  }

  Widget _buildLoadCapacityField(ThemeData theme) {
    return TextFormField(
      controller: controller.loadCapacityController,
      validator: controller.validateLoadCapacity,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: 'الحمولة (طن) *',
        hintText: '7.5',
        prefixIcon: Icon(
          Icons.fitness_center,
          color: theme.colorScheme.primary,
        ),
        suffixText: 'طن',
        labelStyle: TextStyle(color: theme.colorScheme.primary),
      ),
    );
  }

  Widget _buildFuelTypeSelector(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'نوع الوقود',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => DropdownButtonFormField<FuelType>(
              value: controller.selectedFuelType.value,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              dropdownColor: theme.colorScheme.surface,
              items: controller.fuelTypes.map((fuel) {
                return DropdownMenuItem<FuelType>(
                  value: fuel,
                  child: Row(
                    children: [
                      Icon(
                        _getFuelIcon(fuel),
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        fuel.displayName,
                        style: TextStyle(color: theme.colorScheme.onSurface),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  controller.setFuelType(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFuelIcon(FuelType fuelType) {
    switch (fuelType) {
      case FuelType.diesel:
        return Icons.local_gas_station;
      case FuelType.petrol:
        return Icons.local_gas_station_outlined;
      case FuelType.electric:
        return Icons.electric_bolt;
      case FuelType.hybrid:
        return Icons.eco;
    }
  }

  Widget _buildRegistrationExpiryField(ThemeData theme) {
    return TextFormField(
      controller: controller.registrationExpiryController,
      readOnly: true,
      onTap: () =>
          controller.selectDate(controller.registrationExpiryController),
      decoration: InputDecoration(
        labelText: 'تاريخ انتهاء التسجيل',
        hintText: 'اختر التاريخ',
        prefixIcon: Icon(Icons.event, color: theme.colorScheme.primary),
        suffixIcon: Icon(
          Icons.calendar_month,
          color: theme.colorScheme.secondary,
        ),
        labelStyle: TextStyle(color: theme.colorScheme.primary),
      ),
    );
  }

  Widget _buildInsuranceExpiryField(ThemeData theme) {
    return TextFormField(
      controller: controller.insuranceExpiryController,
      readOnly: true,
      onTap: () => controller.selectDate(controller.insuranceExpiryController),
      decoration: InputDecoration(
        labelText: 'تاريخ انتهاء التأمين',
        hintText: 'اختر التاريخ',
        prefixIcon: Icon(Icons.security, color: theme.colorScheme.primary),
        suffixIcon: Icon(
          Icons.calendar_month,
          color: theme.colorScheme.secondary,
        ),
        labelStyle: TextStyle(color: theme.colorScheme.primary),
      ),
    );
  }

  Widget _buildActiveSwitch(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.power_settings_new, color: theme.colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'حالة المركبة',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  'تفعيل المركبة لقبول الشحنات',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Obx(
            () => Switch(
              value: controller.isActive.value,
              onChanged: (value) => controller.isActive.value = value,
              activeColor: theme.colorScheme.secondary,
              activeTrackColor: theme.colorScheme.secondary.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesField(ThemeData theme) {
    return TextFormField(
      controller: controller.notesController,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: 'ملاحظات إضافية',
        hintText: 'أدخل أي ملاحظات أو معلومات إضافية عن المركبة...',
        prefixIcon: Icon(Icons.note_alt, color: theme.colorScheme.primary),
        alignLabelWithHint: true,
        labelStyle: TextStyle(color: theme.colorScheme.primary),
      ),
    );
  }

  Widget _buildSubmitButton(ThemeData theme) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.addVehicle,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            disabledBackgroundColor: theme.colorScheme.surfaceVariant,
            disabledForegroundColor: theme.colorScheme.onSurfaceVariant,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
            shadowColor: theme.colorScheme.primary.withOpacity(0.3),
          ),
          child: controller.isLoading.value
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'جاري الإضافة...',
                      style: TextStyle(
                        fontSize: 16,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle,
                      size: 24,
                      color: theme.colorScheme.onPrimary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'إضافة المركبة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
