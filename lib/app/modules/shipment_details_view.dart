import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import '../controllers/ShipmentDetailsController.dart';
import '../models/LoadModel.dart';

class ShipmentDetailsView extends GetView<DriverShipmentDetailsController> {
  final String loadId;

  ShipmentDetailsView({Key? key, required this.loadId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Get.put(DriverShipmentDetailsController(loadId: loadId));

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final load = controller.load.value;
        if (load == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                SizedBox(height: 16),
                Text('لم يتم العثور على الشحنة', style: TextStyle(fontSize: 18)),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  child: Text('العودة'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildMapSection(),
                _buildLocationInfo(),
                _buildShipmentInfo(),
                _buildStatusActions(),
                _buildTrackingTimeline(),
                _buildDocumentsSection(),
                SizedBox(height: 20),
              ],
            ),
          ),
        );
      }),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Obx(() => Text(
        controller.load.value?.title ?? 'تفاصيل الشحنة',
        style: TextStyle(fontWeight: FontWeight.bold),
      )),
      centerTitle: true,
      backgroundColor: Colors.blue[700],
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: controller.refreshData,
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'call':
                controller.callCustomer();
                break;
              case 'report':
                _showReportIssueDialog();
                break;
              case 'documents':
                controller.uploadDocument();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'call',
              child: Row(children: [
                Icon(Icons.call, color: Colors.green),
                SizedBox(width: 8),
                Text('اتصال بالعميل')
              ]),
            ),
            const PopupMenuItem(
              value: 'report',
              child: Row(children: [
                Icon(Icons.report, color: Colors.orange),
                SizedBox(width: 8),
                Text('الإبلاغ عن مشكلة')
              ]),
            ),
            const PopupMenuItem(
              value: 'documents',
              child: Row(children: [
                Icon(Icons.upload_file, color: Colors.blue),
                SizedBox(width: 8),
                Text('رفع مستند')
              ]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMapSection() {
    return Container(
      height: 300,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Obx(() => GoogleMap(
          onMapCreated: controller.onMapCreated,
          initialCameraPosition: CameraPosition(
            target: LatLng(
              controller.currentLatitude.value != 0
                  ? controller.currentLatitude.value
                  : 24.7136,
              controller.currentLongitude.value != 0
                  ? controller.currentLongitude.value
                  : 46.6753,
            ),
            zoom: 13,
          ),
          markers: controller.markers.value,
          polylines: controller.polylines.value,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          compassEnabled: true,
          trafficEnabled: true,
          zoomControlsEnabled: false,
        )),
      ),
    );
  }

  Widget _buildLocationInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        children: [
          Obx(() => Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.my_location, color: Colors.blue[700], size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'موقعك الحالي',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      controller.currentLocation.value.isEmpty
                          ? 'جاري تحديد الموقع...'
                          : controller.currentLocation.value,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          )),
          if (controller.isTracking.value) ...[
            const Divider(height: 24),
            Obx(() => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricItem(
                  icon: Icons.speed,
                  label: 'السرعة',
                  value: '${controller.currentSpeed.value.toStringAsFixed(1)} كم/س',
                  color: Colors.orange,
                ),
                _buildMetricItem(
                  icon: Icons.navigation,
                  label: 'المسافة',
                  value: '${controller.distanceToDestination.value.toStringAsFixed(1)} كم',
                  color: Colors.purple,
                ),
                _buildMetricItem(
                  icon: Icons.timer,
                  label: 'الوقت',
                  value: '${controller.estimatedMinutes.value} دقيقة',
                  color: Colors.green,
                ),
              ],
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildShipmentInfo() {
    return Obx(() {
      final load = controller.load.value;
      if (load == null) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'معلومات الشحنة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                _buildStatusChip(load.status),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              load.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _buildLocationRow(
              icon: Icons.location_on,
              iconColor: Colors.green,
              label: 'من:',
              location: load.pickupLocation,
              onNavigate: () => controller.navigateToLocation('pickup'),
            ),
            const SizedBox(height: 8),
            _buildLocationRow(
              icon: Icons.flag,
              iconColor: Colors.red,
              label: 'إلى:',
              location: load.deliveryLocation,
              onNavigate: () => controller.navigateToLocation('delivery'),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildDetailItem(
                  icon: Icons.scale,
                  label: 'الوزن',
                  value: '${load.weight} كجم',
                ),
                _buildDetailItem(
                  icon: Icons.straighten,
                  label: 'الأبعاد',
                  value: load.dimensions ?? 'غير محدد',
                ),
                _buildDetailItem(
                  icon: Icons.attach_money,
                  label: 'السعر',
                  value: load.formattedAmount,
                ),
              ],
            ),
            if (load.description != null && load.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'الوصف:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                load.description!,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildLocationRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String location,
    required VoidCallback onNavigate,
  }) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            location,
            style: const TextStyle(fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.directions, size: 20),
          onPressed: onNavigate,
          color: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusChip(LoadStatus status) {
    Color color;
    IconData icon;
    String text;

    switch (status) {
      case LoadStatus.assigned:
        color = Colors.orange;
        icon = Icons.pending;
        text = 'مخصصة';
        break;
      case LoadStatus.pickup:
        color = Colors.blue;
        icon = Icons.local_shipping;
        text = 'التحميل';
        break;
      case LoadStatus.inProgress:
        color = Colors.purple;
        icon = Icons.directions_car;
        text = 'في الطريق';
        break;
      case LoadStatus.completed:
        color = Colors.green;
        icon = Icons.check_circle;
        text = 'مكتملة';
        break;
      case LoadStatus.cancelled:
        color = Colors.red;
        icon = Icons.cancel;
        text = 'ملغية';
        break;
      default:
        color = Colors.grey;
        icon = Icons.info;
        text = status.displayName;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusActions() {
    return Obx(() {
      final load = controller.load.value;
      if (load == null) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'إجراءات الشحنة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (controller.isTracking.value)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.radio_button_checked, color: Colors.green, size: 12),
                        SizedBox(width: 4),
                        Text('التتبع نشط', style: TextStyle(color: Colors.green, fontSize: 12)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            if (load.status == LoadStatus.assigned) ...[
              _buildActionButton(
                icon: Icons.play_arrow,
                label: 'بدء الرحلة',
                color: Colors.green,
                onPressed: controller.startShipment,
              ),
            ] else if (load.status == LoadStatus.inProgress) ...[
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.location_on,
                      label: 'وصلت للتحميل',
                      color: Colors.blue,
                      onPressed: controller.arriveAtPickup,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.camera_alt,
                      label: 'التقاط صورة',
                      color: Colors.purple,
                      onPressed: _showPhotoOptions,
                    ),
                  ),
                ],
              ),
            ] else if (load.status == LoadStatus.pickup) ...[
              _buildActionButton(
                icon: Icons.check_circle,
                label: 'تم التحميل - بدء التوصيل',
                color: Colors.orange,
                onPressed: controller.completePickup,
              ),
            ],

            if (load.status != LoadStatus.completed &&
                load.status != LoadStatus.cancelled) ...[
              const SizedBox(height: 12),
              _buildActionButton(
                icon: Icons.done_all,
                label: 'تأكيد التسليم',
                color: Colors.green[700]!,
                onPressed: controller.completeDelivery,
              ),
            ],

            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _showAddUpdateDialog,
              icon: const Icon(Icons.add_comment),
              label: const Text('إضافة تحديث'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Obx(() => ElevatedButton.icon(
      onPressed: controller.isUpdating.value ? null : onPressed,
      icon: controller.isUpdating.value
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      )
          : Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ));
  }

  Widget _buildTrackingTimeline() {
    return Obx(() {
      final load = controller.load.value;
      if (load == null || load.trackingUpdates.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'سجل التتبع',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...load.trackingUpdates.reversed.map((update) {
              return _buildTimelineItem(update);
            }).toList(),
          ],
        ),
      );
    });
  }

  Widget _buildTimelineItem(TrackingUpdate update) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: update.status != null
                ? _getStatusColor(update.status!)
                : Colors.grey,
            width: 3,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (update.status != null
                  ? _getStatusColor(update.status!)
                  : Colors.grey)
                  .withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              update.status != null
                  ? _getStatusIcon(update.status!)
                  : Icons.info,
              color: update.status != null
                  ? _getStatusColor(update.status!)
                  : Colors.grey,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  update.description,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        update.location,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDateTime(update.timestamp),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsSection() {
    return Obx(() {
      final load = controller.load.value;
      if (load == null || load.documents.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'المستندات والصور',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add_photo_alternate),
                  onPressed: _showPhotoOptions,
                  color: Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: load.documents.length,
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () => _viewDocument(load.documents[index]),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                      color: Colors.grey[50],
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.insert_drive_file, size: 30),
                        SizedBox(height: 4),
                        Text('مستند', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }

  void _showPhotoOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'إضافة صورة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('التقاط صورة'),
              onTap: () {
                Get.back();
                controller.takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('اختيار من المعرض'),
              onTap: () {
                Get.back();
                controller.chooseFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddUpdateDialog() {
    final TextEditingController textController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('إضافة تحديث'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            labelText: 'وصف التحديث',
            hintText: 'اكتب وصف للتحديث',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (textController.text.trim().isNotEmpty) {
                Get.back();
                controller.addCustomUpdate(textController.text.trim());
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showReportIssueDialog() {
    final TextEditingController textController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('الإبلاغ عن مشكلة'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            labelText: 'وصف المشكلة',
            hintText: 'اشرح المشكلة التي تواجهها',
            border: OutlineInputBorder(),
          ),
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (textController.text.trim().isNotEmpty) {
                Get.back();
                controller.reportIssue(textController.text.trim());
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  void _viewDocument(String url) {
    print('Viewing document: $url');
  }

  Color _getStatusColor(LoadStatus status) {
    switch (status) {
      case LoadStatus.assigned:
        return Colors.orange;
      case LoadStatus.pickup:
        return Colors.blue;
      case LoadStatus.inProgress:
        return Colors.purple;
      case LoadStatus.completed:
        return Colors.green;
      case LoadStatus.cancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(LoadStatus status) {
    switch (status) {
      case LoadStatus.assigned:
        return Icons.pending;
      case LoadStatus.pickup:
        return Icons.local_shipping;
      case LoadStatus.inProgress:
        return Icons.directions_car;
      case LoadStatus.completed:
        return Icons.check_circle;
      case LoadStatus.cancelled:
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }
}