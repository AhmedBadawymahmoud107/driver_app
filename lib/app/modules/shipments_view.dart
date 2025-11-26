// lib/app/views/ShipmentsView.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../controllers/MainController.dart';
import '../controllers/ShipmentsController.dart';
import '../models/LoadModel.dart';
import '../models/shipment_enums.dart';
import '../theme/app_theme.dart';

class ShipmentsView extends GetView<ShipmentsController> {
  const ShipmentsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(ShipmentsController());
    _initializeLocaleData();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildStatusTabs(),
          _buildStatsSection(),
          Expanded(child: _buildShipmentsList()),
        ],
      ),
    );
  }

  void _initializeLocaleData() {
    try {
      initializeDateFormatting('ar', null).catchError((error) {
        print('⚠️ Could not initialize Arabic locale: $error');
      });
    } catch (e) {
      print('⚠️ Locale initialization error: $e');
    }
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('رحلاتي'),
      centerTitle: true,
      backgroundColor: AppTheme.primaryColor,
      foregroundColor: Colors.white,
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: controller.refreshShipments),
        IconButton(icon: const Icon(Icons.search), onPressed: _showSearchDialog),
        PopupMenuButton<String>(
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'filter_date', child: Row(children: [Icon(Icons.date_range), SizedBox(width: 8), Text('تصفية بالتاريخ')])),
            const PopupMenuItem(value: 'statistics', child: Row(children: [Icon(Icons.analytics), SizedBox(width: 8), Text('الإحصائيات')])),
            const PopupMenuItem(value: 'export', child: Row(children: [Icon(Icons.download), SizedBox(width: 8), Text('تصدير البيانات')])),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusTabs() {
    return Container(
      color: Colors.white,
      child: Obx(() => Row(
        children: [
          Expanded(child: _buildTabButton('الكل', ShipmentStatusFilter.all, controller.selectedStatus.value == ShipmentStatusFilter.all)),
          Expanded(child: _buildTabButton('جارية', ShipmentStatusFilter.active, controller.selectedStatus.value == ShipmentStatusFilter.active)),
          Expanded(child: _buildTabButton('مكتملة', ShipmentStatusFilter.completed, controller.selectedStatus.value == ShipmentStatusFilter.completed)),
          Expanded(child: _buildTabButton('ملغاة', ShipmentStatusFilter.cancelled, controller.selectedStatus.value == ShipmentStatusFilter.cancelled)),
        ],
      )),
    );
  }

  Widget _buildTabButton(String title, ShipmentStatusFilter status, bool isSelected) {
    return InkWell(
      onTap: () => controller.setStatusFilter(status),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: isSelected ? AppTheme.primaryColor : Colors.transparent, width: 2)),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Obx(() => Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Expanded(child: _buildStatItem('نشطة', controller.activeCount.toString(), Icons.local_shipping, AppTheme.primaryColor)),
          Expanded(child: _buildStatItem('مكتملة', controller.completedCount.toString(), Icons.check_circle, AppTheme.successColor ?? Colors.green)),
          Expanded(child: _buildStatItem('الأرباح', '${controller.totalEarnings.toStringAsFixed(0)} ر.س', Icons.monetization_on, AppTheme.warningColor ?? Colors.orange)),
          Expanded(child: _buildStatItem('التقييم', controller.averageRating.toStringAsFixed(1), Icons.star, AppTheme.accentColor ?? Colors.amber)),
        ],
      ),
    ));
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
      ],
    );
  }

  Widget _buildShipmentsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor)),
              const SizedBox(height: 16),
              Text('جاري تحميل الشحنات...', style: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 16)),
            ],
          ),
        );
      }

      if (controller.filteredShipments.isEmpty) return _buildEmptyState();

      return RefreshIndicator(
        onRefresh: controller.refreshShipments,
        color: AppTheme.primaryColor,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.filteredShipments.length,
          itemBuilder: (context, index) => _buildShipmentCard(controller.filteredShipments[index]),
        ),
      );
    });
  }

  Widget _buildShipmentCard(LoadModel load) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showShipmentDetails(load),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(load.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor))),
                  _buildStatusChip(load.status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: AppTheme.textSecondaryColor),
                  const SizedBox(width: 4),
                  Expanded(child: Text('${load.pickupLocation} → ${load.deliveryLocation}', style: TextStyle(fontSize: 14, color: AppTheme.textSecondaryColor))),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildInfoChip(Icons.monetization_on, load.formattedAmount),
                  const SizedBox(width: 8),
                  _buildInfoChip(Icons.local_shipping, load.vehicleType.name),
                ],
              ),
              const SizedBox(height: 12),
              if (load.status == LoadStatus.inProgress) ...[
                _buildProgressSection(load),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Text('تاريخ الإنشاء: ${_formatDate(load.createdAt)}', style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
                  const Spacer(),
                  if (load.updatedAt != null && load.updatedAt != load.createdAt)
                    Text('آخر تحديث: ${_formatDate(load.updatedAt!)}', style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
                ],
              ),
              const SizedBox(height: 12),
              _buildActionButtons(load),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(LoadStatus status) {
    Color color;
    String text;

    switch (status) {
      case LoadStatus.assigned:
        color = AppTheme.warningColor ?? Colors.orange;
        text = 'مخصصة';
        break;
      case LoadStatus.pickup:
        color = AppTheme.primaryColor;
        text = 'استلام';
        break;
      case LoadStatus.inProgress:
        color = Colors.purple;
        text = 'في الطريق';
        break;
      case LoadStatus.completed:
        color = AppTheme.successColor ?? Colors.green;
        text = 'مكتملة';
        break;
      case LoadStatus.cancelled:
        color = AppTheme.errorColor ?? Colors.red;
        text = 'ملغاة';
        break;
      default:
        color = Colors.grey;
        text = status.displayName;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: AppTheme.surfaceColor ?? Colors.grey[100], borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondaryColor),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
        ],
      ),
    );
  }

  Widget _buildProgressSection(LoadModel load) {
    final progress = _calculateProgress(load);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 8),
              Text('حالة الرحلة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              const Spacer(),
              Text('${(progress * 100).toInt()}% مكتمل', style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryColor)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.surfaceColor ?? Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(LoadModel load) {
    switch (load.status) {
      case LoadStatus.assigned:
        return Row(
          children: [
            Expanded(child: OutlinedButton(onPressed: () => _showShipmentDetails(load), style: OutlinedButton.styleFrom(foregroundColor: AppTheme.primaryColor, side: BorderSide(color: AppTheme.primaryColor)), child: const Text('عرض التفاصيل'))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(onPressed: () => controller.startShipment(load.id), style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successColor ?? Colors.green, foregroundColor: Colors.white), child: const Text('بدء الرحلة'))),
          ],
        );
      case LoadStatus.pickup:
      case LoadStatus.inProgress:
        return Row(
          children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => _showLocationTracking(load), icon: const Icon(Icons.location_on, size: 16), label: const Text('تتبع الموقع'), style: OutlinedButton.styleFrom(foregroundColor: AppTheme.primaryColor, side: BorderSide(color: AppTheme.primaryColor)))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(onPressed: () => controller.completeShipment(load.id), style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white), child: const Text('إنهاء الرحلة'))),
          ],
        );
      case LoadStatus.completed:
      case LoadStatus.cancelled:
      default:
        return Row(
          children: [
            Expanded(child: OutlinedButton(onPressed: () => _showShipmentDetails(load), style: OutlinedButton.styleFrom(foregroundColor: AppTheme.primaryColor, side: BorderSide(color: AppTheme.primaryColor)), child: const Text('عرض التفاصيل'))),
            if (load.status == LoadStatus.completed) ...[
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton.icon(onPressed: () => _downloadInvoice(load), icon: const Icon(Icons.download, size: 16), label: const Text('الفاتورة'), style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white))),
            ],
          ],
        );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.route_outlined, size: 80, color: AppTheme.textSecondaryColor?.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text('لا توجد رحلات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textSecondaryColor)),
          const SizedBox(height: 8),
          Text('لم تبدأ أي رحلات بعد', style: TextStyle(fontSize: 14, color: AppTheme.textSecondaryColor?.withOpacity(0.7))),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              try {
                Get.find<MainController>().changeTab(1);
              } catch (e) {
                Get.snackbar('خطأ', 'فشل في التنقل', snackPosition: SnackPosition.TOP, backgroundColor: AppTheme.errorColor ?? Colors.red, colorText: Colors.white);
              }
            },
            icon: const Icon(Icons.search),
            label: const Text('تصفح الشحنات'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
          ),
        ],
      ),
    );
  }

  double _calculateProgress(LoadModel load) {
    switch (load.status) {
      case LoadStatus.assigned: return 0.0;
      case LoadStatus.pickup: return 0.3;
      case LoadStatus.inProgress: return 0.7;
      case LoadStatus.completed: return 1.0;
      default: return 0.0;
    }
  }

  void _showShipmentDetails(LoadModel load) {
    Get.toNamed('/shipment-details', arguments: {'loadId': load.id});
  }

  void _showLocationTracking(LoadModel load) {
    Get.toNamed('/location-tracking', arguments: {'load': load});
  }

  void _downloadInvoice(LoadModel load) {
    Get.snackbar('تحميل الفاتورة', 'سيتم تحميل الفاتورة قريباً...', snackPosition: SnackPosition.TOP, duration: const Duration(seconds: 2), backgroundColor: AppTheme.primaryColor, colorText: Colors.white);
  }

  void _showSearchDialog() {
    final TextEditingController searchController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('البحث في الرحلات'),
        content: TextField(
          controller: searchController,
          decoration: InputDecoration(
            hintText: 'ابحث بالموقع، رقم المركبة، أو اسم السائق',
            prefixIcon: Icon(Icons.search, color: AppTheme.primaryColor),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppTheme.primaryColor)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppTheme.primaryColor, width: 2)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('إلغاء', style: TextStyle(color: AppTheme.textSecondaryColor))),
          ElevatedButton(onPressed: () { controller.searchShipments(searchController.text); Get.back(); }, style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white), child: const Text('بحث')),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'filter_date': _showDateFilterDialog(); break;
      case 'statistics': _showStatisticsDialog(); break;
      case 'export': _exportData(); break;
    }
  }

  void _showDateFilterDialog() {
    Get.snackbar('تصفية بالتاريخ', 'سيتم إضافة هذه الميزة قريباً', snackPosition: SnackPosition.TOP, backgroundColor: AppTheme.warningColor ?? Colors.orange, colorText: Colors.white);
  }

  void _showStatisticsDialog() {
    final stats = controller.getShipmentsStatistics();
    Get.dialog(
      AlertDialog(
        title: const Text('إحصائيات الرحلات'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatRow('إجمالي الرحلات', stats['total_shipments'].toString()),
              _buildStatRow('الرحلات المكتملة', stats['completed_shipments'].toString()),
              _buildStatRow('الرحلات النشطة', stats['active_shipments'].toString()),
              _buildStatRow('الرحلات الملغاة', stats['cancelled_shipments'].toString()),
              _buildStatRow('معدل الإنجاز', '${stats['completion_rate'].toStringAsFixed(1)}%'),
              _buildStatRow('إجمالي الأرباح', '${stats['total_earnings'].toStringAsFixed(2)} ريال'),
              _buildStatRow('متوسط التقييم', stats['average_rating'].toStringAsFixed(1)),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Get.back(), style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor), child: const Text('إغلاق'))],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor)),
          Text(label, style: TextStyle(color: AppTheme.textSecondaryColor)),
        ],
      ),
    );
  }

  void _exportData() {
    Get.snackbar('تصدير البيانات', 'سيتم تصدير البيانات قريباً', snackPosition: SnackPosition.TOP, backgroundColor: AppTheme.primaryColor, colorText: Colors.white);
  }

  String _formatDate(DateTime date) {
    try {
      return DateFormat('dd/MM/yyyy', 'ar').format(date);
    } catch (e) {
      try {
        return DateFormat('dd/MM/yyyy').format(date);
      } catch (e2) {
        return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      }
    }
  }
}