import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/AvailableLoadsController.dart';
import '../models/LoadModel.dart';
import '../models/vehicle_model.dart';
import '../theme/app_theme.dart';

class AvailableLoadsView extends GetView<AvailableLoadsController> {
  const AvailableLoadsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(AvailableLoadsController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(child: _buildLoadsList()),
        ],
      ),
      floatingActionButton: _buildRefreshFAB(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'الشحنات المتاحة',
        textDirection: TextDirection.rtl,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      backgroundColor: AppTheme.primaryColor,
      elevation: 2,
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 8),
              Obx(
                () => FilterChip(
                  label: const Text(
                    'قريب مني',
                    textDirection: TextDirection.rtl,
                  ),
                  selected: controller.showNearbyOnly.value,
                  onSelected: (bool value) =>
                      controller.toggleNearbyFilter(value),
                  selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                  checkmarkColor: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(
                  () => DropdownButtonFormField<String>(
                    value: controller.selectedDistance.value.isNotEmpty
                        ? controller.selectedDistance.value
                        : null,
                    decoration: InputDecoration(
                      labelText: 'المسافة',
                      prefixIcon: Icon(
                        Icons.location_on,
                        color: AppTheme.primaryColor,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppTheme.primaryColor,
                          width: 2,
                        ),
                      ),
                    ),
                    items: controller.distanceRanges.map((String range) {
                      return DropdownMenuItem<String>(
                        value: range,
                        child: Text(range, textDirection: TextDirection.rtl),
                      );
                    }).toList(),
                    onChanged: (String? value) =>
                        controller.setDistanceFilter(value),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Spacer(),
              TextButton.icon(
                onPressed: () => controller.clearFilters(),
                icon: const Icon(Icons.clear, size: 20),
                label: const Text(
                  'مسح الفلاتر',
                  textDirection: TextDirection.rtl,
                ),
                style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'جاري تحميل الشحنات...',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );
      }

      if (controller.filteredLoads.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        onRefresh: () => controller.refreshLoads(),
        color: AppTheme.primaryColor,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.filteredLoads.length,
          itemBuilder: (context, index) {
            final load = controller.filteredLoads[index];
            return _buildEnhancedLoadCard(load);
          },
        ),
      );
    });
  }

  Widget _buildEnhancedLoadCard(LoadModel load) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showLoadDetails(load),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // Header with urgent badge
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: load.isUrgent ? Colors.red.shade50 : Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (load.isUrgent)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'عاجل',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                              ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                load.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      load.formattedBudget,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Locations with better styling
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.location_on,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                load.pickupLocation,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: Container(
                            height: 20,
                            width: 1,
                            color: Colors.grey[400],
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.flag,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                load.deliveryLocation,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                textDirection: TextDirection.rtl,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Info chips with icons
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildEnhancedInfoChip(
                        Icons.local_shipping,
                        load.vehicleType.displayName,
                        Colors.orange,
                      ),
                      _buildEnhancedInfoChip(
                        Icons.scale,
                        load.formattedWeight,
                        Colors.blue,
                      ),
                      if (load.distance != null)
                        _buildEnhancedInfoChip(
                          Icons.route,
                          load.formattedDistance,
                          Colors.green,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showLoadDetails(load),
                          icon: const Icon(Icons.info_outline, size: 20),
                          label: const Text(
                            'التفاصيل',
                            textDirection: TextDirection.rtl,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryColor,
                            side: BorderSide(color: AppTheme.primaryColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _showBidDialog(load),
                          icon: const Icon(Icons.local_offer, size: 20),
                          label: const Text(
                            'تقديم عرض',
                            textDirection: TextDirection.rtl,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.secondaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.local_shipping_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'لا توجد شحنات متاحة',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 8),
          Text(
            'جرب تغيير الفلاتر أو انتظر شحنات جديدة',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => controller.refreshLoads(),
            icon: const Icon(Icons.refresh),
            label: const Text('تحديث', textDirection: TextDirection.rtl),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshFAB() {
    return Obx(
      () => FloatingActionButton(
        onPressed: controller.isLoading.value
            ? null
            : () => controller.refreshLoads(),
        backgroundColor: AppTheme.secondaryColor,
        child: controller.isLoading.value
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.refresh),
      ),
    );
  }

  void _showLoadDetails(LoadModel load) {
    Get.toNamed('/load-details', arguments: load);
  }

  void _showBidDialog(LoadModel load) {
    final TextEditingController bidAmountController = TextEditingController();
    final TextEditingController notesController = TextEditingController();
    final RxBool isSubmitting = false.obs;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'تقديم عرض',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 16),
              Text(
                load.title,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: bidAmountController,
                decoration: InputDecoration(
                  labelText: 'مبلغ العرض (دينار)',
                  prefixIcon: Icon(
                    Icons.monetization_on,
                    color: AppTheme.primaryColor,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: AppTheme.primaryColor,
                      width: 2,
                    ),
                  ),
                ),
                keyboardType: TextInputType.number,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  prefixIcon: Icon(Icons.note, color: AppTheme.primaryColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: AppTheme.primaryColor,
                      width: 2,
                    ),
                  ),
                ),
                maxLines: 3,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      child: const Text(
                        'إلغاء',
                        textDirection: TextDirection.rtl,
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => ElevatedButton(
                        onPressed: isSubmitting.value
                            ? null
                            : () async {
                                final bidAmountText = bidAmountController.text
                                    .trim();
                                if (bidAmountText.isEmpty) {
                                  Get.snackbar(
                                    'خطأ',
                                    'يرجى إدخال مبلغ العرض',
                                    snackPosition: SnackPosition.TOP,
                                    backgroundColor: Colors.red[100],
                                    colorText: Colors.red[800],
                                  );
                                  return;
                                }

                                final bidAmount = double.tryParse(
                                  bidAmountText,
                                );
                                if (bidAmount == null || bidAmount <= 0) {
                                  Get.snackbar(
                                    'خطأ',
                                    'يرجى إدخال مبلغ صحيح',
                                    snackPosition: SnackPosition.TOP,
                                    backgroundColor: Colors.red[100],
                                    colorText: Colors.red[800],
                                  );
                                  return;
                                }

                                isSubmitting.value = true;

                                final estimatedPickup = DateTime.now().add(
                                  const Duration(days: 1),
                                );
                                final estimatedDelivery = DateTime.now().add(
                                  const Duration(days: 3),
                                );

                                final success = await controller.submitBid(
                                  load: load,
                                  bidAmount: bidAmount,
                                  estimatedPickup: estimatedPickup,
                                  estimatedDelivery: estimatedDelivery,
                                  notes: notesController.text.trim().isEmpty
                                      ? ""
                                      : notesController.text.trim(),
                                );

                                // Close the bid dialog after showing success message
                                if (success) {
                                  Get.back();
                                }

                                isSubmitting.value = false;
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.secondaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: isSubmitting.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                'تقديم العرض',
                                textDirection: TextDirection.rtl,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
