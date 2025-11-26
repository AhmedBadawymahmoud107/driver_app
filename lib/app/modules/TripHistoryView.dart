import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/TripHistoryController.dart';
import '../theme/app_theme.dart';


class TripHistoryView extends GetView<TripHistoryController> {
  const TripHistoryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(TripHistoryController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildStatsHeader(),
          _buildFilterTabs(),
          Expanded(child: _buildTripsList()),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'سجل الرحلات',
        textDirection: TextDirection.rtl,
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: controller.showFilterDialog,
        ),
        IconButton(
          icon: const Icon(Icons.file_download),
          onPressed: controller.exportTripHistory,
        ),
      ],
    );
  }

  Widget _buildStatsHeader() {
    return Obx(() => Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'إجمالي الرحلات',
                  '${controller.totalTrips}',
                  Icons.local_shipping,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'إجمالي الأرباح',
                  '${controller.totalEarnings.toStringAsFixed(0)} دينار',
                  Icons.monetization_on,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'متوسط الأرباح',
                  '${controller.averageEarnings.toStringAsFixed(0)} دينار',
                  Icons.trending_up,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'معدل الإكمال',
                  '${controller.completionRate.toStringAsFixed(1)}%',
                  Icons.check_circle,
                ),
              ),
            ],
          ),
        ],
      ),
    ));
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      color: Colors.white,
      child: Obx(() => Row(
        children: [
          Expanded(
            child: _buildTabButton(
              'الكل',
              'all',
              controller.selectedFilter.value == 'all',
            ),
          ),
          Expanded(
            child: _buildTabButton(
              'مكتملة',
              'completed',
              controller.selectedFilter.value == 'completed',
            ),
          ),
          Expanded(
            child: _buildTabButton(
              'ملغاة',
              'cancelled',
              controller.selectedFilter.value == 'cancelled',
            ),
          ),
          Expanded(
            child: _buildTabButton(
              'هذا الشهر',
              'this_month',
              controller.selectedFilter.value == 'this_month',
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildTabButton(String title, String filter, bool isSelected) {
    return InkWell(
      onTap: () => controller.setFilter(filter),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppTheme.primaryColor : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppTheme.primaryColor : Colors.grey[600],
          ),
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }

  Widget _buildTripsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.filteredTrips.isEmpty) {
        return _buildEmptyState();
      }

      return RefreshIndicator(
        onRefresh: controller.refreshTrips,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.filteredTrips.length,
          itemBuilder: (context, index) {
            final trip = controller.filteredTrips[index];
            return _buildTripCard(trip);
          },
        ),
      );
    });
  }

  Widget _buildTripCard(Map<String, dynamic> trip) {
    final status = trip['status'] ?? 'completed';
    final earnings = (trip['earnings'] ?? 0).toDouble();
    final startDate = trip['startDate'] as DateTime? ?? DateTime.now();
    final endDate = trip['endDate'] as DateTime?;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showTripDetails(trip),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      trip['title'] ?? 'رحلة شحن',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                  _buildStatusChip(status),
                ],
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${trip['pickupLocation'] ?? ''} → ${trip['deliveryLocation'] ?? ''}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  _buildInfoChip(Icons.monetization_on, '${earnings.toStringAsFixed(0)} ريال'),
                  const SizedBox(width: 8),
                  _buildInfoChip(Icons.scale, '${trip['weight'] ?? 0} كيلو'),
                  const SizedBox(width: 8),
                  _buildInfoChip(Icons.local_shipping, trip['vehicleType'] ?? ''),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'بدأت: ${_formatDate(startDate)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  if (endDate != null) ...[
                    const SizedBox(width: 16),
                    Icon(Icons.flag, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      'انتهت: ${_formatDate(endDate)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ],
              ),

              if (trip['rating'] != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.star, size: 16, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text(
                      'التقييم: ${trip['rating']}',
                      style: const TextStyle(fontSize: 12),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String text;

    switch (status) {
      case 'completed':
        color = Colors.green;
        text = 'مكتملة';
        break;
      case 'cancelled':
        color = Colors.red;
        text = 'ملغاة';
        break;
      case 'in_progress':
        color = Colors.blue;
        text = 'جارية';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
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
          Icon(
            Icons.history,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'لا يوجد سجل رحلات',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 8),
          Text(
            'ستظهر رحلاتك المكتملة هنا',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  void _showTripDetails(Map<String, dynamic> trip) {
    Get.dialog(
      AlertDialog(
        title: const Text('تفاصيل الرحلة', textDirection: TextDirection.rtl),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('العنوان:', trip['title'] ?? ''),
              _buildDetailRow('من:', trip['pickupLocation'] ?? ''),
              _buildDetailRow('إلى:', trip['deliveryLocation'] ?? ''),
              _buildDetailRow('الأرباح:', '${trip['earnings'] ?? 0} ريال'),
              _buildDetailRow('الوزن:', '${trip['weight'] ?? 0} كيلو'),
              _buildDetailRow('نوع المركبة:', trip['vehicleType'] ?? ''),
              _buildDetailRow('تاريخ البدء:', _formatDate(trip['startDate'] as DateTime? ?? DateTime.now())),
              if (trip['endDate'] != null)
                _buildDetailRow('تاريخ الانتهاء:', _formatDate(trip['endDate'])),
              if (trip['rating'] != null)
                _buildDetailRow('التقييم:', '${trip['rating']} نجوم'),
              if (trip['customerFeedback'] != null)
                _buildDetailRow('ملاحظات العميل:', trip['customerFeedback']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إغلاق', textDirection: TextDirection.rtl),
          ),
          if (trip['status'] == 'completed')
            ElevatedButton(
              onPressed: () {
                Get.back();
                controller.downloadInvoice(trip['id']);
              },
              child: const Text('تحميل الفاتورة', textDirection: TextDirection.rtl),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
              textDirection: TextDirection.rtl,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}