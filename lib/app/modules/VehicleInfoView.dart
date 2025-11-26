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
      title: const Text('معلومات المركبة', textDirection: TextDirection.rtl),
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

      return DefaultTabController(
        length: 2,
        child: Column(
          children: [
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                children: [_buildPendingSection(), _buildAcceptedSection()],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        labelColor: AppTheme.primaryColor,
        unselectedLabelColor: Colors.grey,
        indicatorColor: AppTheme.primaryColor,
        indicatorWeight: 3,
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.pending, size: 20),
                const SizedBox(width: 8),
                Text('في الانتظار'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${controller.pendingVehicles.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, size: 20),
                const SizedBox(width: 8),
                Text('مقبولة'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${controller.approvedVehicles.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingSection() {
    return Obx(() {
      if (controller.pendingVehicles.isEmpty) {
        return _buildEmptySectionState(
          icon: Icons.pending,
          title: 'لا توجد مركبات في الانتظار',
          message: 'جميع المركبات الخاصة بك مقبولة',
          color: Colors.orange,
        );
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: controller.pendingVehicles
              .map((vehicle) => _buildVehicleCard(vehicle))
              .toList(),
        ),
      );
    });
  }

  Widget _buildAcceptedSection() {
    return Obx(() {
      if (controller.approvedVehicles.isEmpty) {
        return _buildEmptySectionState(
          icon: Icons.check_circle,
          title: 'لا توجد مركبات مقبولة',
          message: 'لم يتم قبول أي مركبة بعد',
          color: Colors.green,
        );
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: controller.approvedVehicles
              .map((vehicle) => _buildVehicleCard(vehicle))
              .toList(),
        ),
      );
    });
  }

  Widget _buildEmptySectionState({
    required IconData icon,
    required String title,
    required String message,
    required Color color,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 64, color: color),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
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
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: 8),
                      _buildApprovalStatusBadge(vehicle.approvalStatus),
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
          Text(text, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildApprovalStatusBadge(VehicleApprovalStatus status) {
    Color color;
    IconData icon;

    switch (status) {
      case VehicleApprovalStatus.pending:
        color = Colors.orange;
        icon = Icons.pending;
        break;
      case VehicleApprovalStatus.approved:
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case VehicleApprovalStatus.rejected:
        color = Colors.red;
        icon = Icons.cancel;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status.displayName,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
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
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 8),
          Text(
            'أضف مركبتك الأولى لبدء تلقي طلبات الشحن\nسيتم مراجعة المركبة من قبل الإدارة',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddVehicleDialog,
            icon: const Icon(Icons.add),
            label: const Text('إضافة مركبة', textDirection: TextDirection.rtl),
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
          Expanded(child: Text(value, textDirection: TextDirection.rtl)),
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
