import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/VehicleInfoController.dart';
import '../models/vehicle_model.dart';
import '../theme/app_theme.dart';

class VehicleInfoView extends GetView<VehicleInfoController> {
  const VehicleInfoView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(VehicleInfoController());

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return _buildBody();
      }),
      floatingActionButton: _buildAddVehicleFAB(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'معلومات المركبة',
        textDirection: TextDirection.rtl,
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: controller.refreshVehicles,
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.vehicles.isEmpty) {
        return _buildEmptyState();
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.vehicles.length,
        itemBuilder: (context, index) {
          final vehicle = controller.vehicles[index];
          return _buildVehicleCard(vehicle);
        },
      );
    });
  }

  Widget _buildVehicleCard(VehicleModel vehicle) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getVehicleIcon(vehicle.vehicleType),
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicle.vehicleNumber,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        vehicle.vehicleType.displayName,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleMenuAction(value, vehicle),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('تعديل', textDirection: TextDirection.rtl),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('حذف', textDirection: TextDirection.rtl),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                const SizedBox(width: 8),
                const SizedBox(width: 8),
                _buildInfoChip(Icons.scale, '${vehicle.loadCapacity} كيلو'),
              ],
            ),


            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _viewVehicleDetails(vehicle),
                    icon: const Icon(Icons.info_outline),
                    label: const Text(
                      'التفاصيل',
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _editVehicle(vehicle),
                    icon: const Icon(Icons.edit),
                    label: const Text(
                      'تعديل',
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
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
            Icons.directions_car_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد مركبات مسجلة',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 8),
          Text(
            'أضف مركبتك الأولى لبدء تلقي طلبات الشحن',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddVehicleDialog,
            icon: const Icon(Icons.add),
            label: const Text(
              'إضافة مركبة',
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddVehicleFAB() {
    return FloatingActionButton(
      onPressed: _showAddVehicleDialog,
      backgroundColor: AppTheme.secondaryColor,
      child: const Icon(Icons.add),
    );
  }

  void _handleMenuAction(String action, VehicleModel vehicle) {
    switch (action) {
      case 'edit':
        _editVehicle(vehicle);
        break;
      case 'delete':
        _deleteVehicle(vehicle);
        break;
    }
  }

  void _viewVehicleDetails(VehicleModel vehicle) {
    Get.dialog(
      AlertDialog(
        title: const Text('تفاصيل المركبة', textDirection: TextDirection.rtl),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('رقم المركبة:', vehicle.vehicleNumber),
              _buildDetailRow('النوع:', vehicle.vehicleType.displayName),
              _buildDetailRow('الموديل:', vehicle.model),
              _buildDetailRow('الحمولة:', '${vehicle.loadCapacity} كيلو'),

            ],
          ),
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

  void _editVehicle(VehicleModel vehicle) {
    Get.toNamed('/edit-vehicle', arguments: {'vehicle': vehicle});
  }

  void _deleteVehicle(VehicleModel vehicle) {
    Get.dialog(
      AlertDialog(
        title: const Text('حذف المركبة', textDirection: TextDirection.rtl),
        content: Text(
          'هل أنت متأكد من حذف المركبة ${vehicle.vehicleNumber}؟',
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
              controller.deleteVehicle(vehicle.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  void _showAddVehicleDialog() {
    Get.toNamed('/add-vehicle');
  }

  IconData _getVehicleIcon(VehicleType type) {
    switch (type) {
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.van:
        return Icons.airport_shuttle;
      case VehicleType.pickup:
        return Icons.directions_car;
      case VehicleType.trailer:
        return Icons.rv_hookup;
      default:
        return Icons.directions_car;
    }
  }

  Color _getExpiryColor(DateTime expiryDate) {
    final now = DateTime.now();
    final difference = expiryDate.difference(now).inDays;

    if (difference < 0) {
      return Colors.red; // Expired
    } else if (difference < 30) {
      return Colors.orange; // Expiring soon
    } else {
      return Colors.green; // Valid
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}