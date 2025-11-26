// lib/app/controllers/ShipmentsController.dart

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/LoadModel.dart';
import '../services/firestore_service.dart';
import '../models/shipment_enums.dart';

class ShipmentsController extends GetxController {
  final RxList<LoadModel> shipments = <LoadModel>[].obs;
  final RxList<LoadModel> filteredShipments = <LoadModel>[].obs;
  final RxBool isLoading = false.obs;
  final Rx<ShipmentStatusFilter> selectedStatus = ShipmentStatusFilter.all.obs;

  final RxInt activeCount = 0.obs;
  final RxInt completedCount = 0.obs;
  final RxDouble totalEarnings = 0.0.obs;
  final RxDouble averageRating = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadShipments();
  }

  Future<void> loadShipments() async {
    try {
      isLoading.value = true;

      final driverId = FirestoreService.currentDriverId;
      if (driverId == null) return;

      FirebaseFirestore.instance
          .collection('loads')
          .where('assignedDriverId', isEqualTo: driverId)
          .snapshots()
          .listen((snapshot) {
            final loads = <LoadModel>[];

            for (final doc in snapshot.docs) {
              final data = doc.data();
              data['id'] = doc.id;
              loads.add(LoadModel.fromMap(data));
            }

            shipments.value = loads;
            _filterShipments();
            _calculateStatistics();
          });
    } catch (e) {
      print('Error loading shipments: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _filterShipments() {
    switch (selectedStatus.value) {
      case ShipmentStatusFilter.all:
        filteredShipments.value = shipments;
        break;
      case ShipmentStatusFilter.active:
        filteredShipments.value = shipments
            .where(
              (s) =>
                  s.status == LoadStatus.assigned ||
                  s.status == LoadStatus.pickup ||
                  s.status == LoadStatus.inProgress,
            )
            .toList();
        break;
      case ShipmentStatusFilter.completed:
        filteredShipments.value = shipments
            .where((s) => s.status == LoadStatus.completed)
            .toList();
        break;
      case ShipmentStatusFilter.cancelled:
        filteredShipments.value = shipments
            .where((s) => s.status == LoadStatus.cancelled)
            .toList();
        break;
    }
  }

  void _calculateStatistics() {
    activeCount.value = shipments
        .where(
          (s) =>
              s.status == LoadStatus.assigned ||
              s.status == LoadStatus.pickup ||
              s.status == LoadStatus.inProgress,
        )
        .length;

    completedCount.value = shipments
        .where((s) => s.status == LoadStatus.completed)
        .length;

    totalEarnings.value = shipments
        .where((s) => s.status == LoadStatus.completed)
        .fold(0.0, (sum, s) => sum + (s.acceptedBidAmount ?? s.budget));

    final completedShipments = shipments
        .where((s) => s.status == LoadStatus.completed)
        .toList();

    if (completedShipments.isNotEmpty) {
      final totalRating = completedShipments.fold(
        0.0,
        (sum, s) => sum + (s.driverRating ?? 0.0),
      );
      averageRating.value = totalRating / completedShipments.length;
    }
  }

  void setStatusFilter(ShipmentStatusFilter filter) {
    selectedStatus.value = filter;
    _filterShipments();
  }

  void searchShipments(String query) {
    if (query.isEmpty) {
      _filterShipments();
      return;
    }

    final searchQuery = query.toLowerCase();
    filteredShipments.value = shipments
        .where(
          (s) =>
              s.pickupLocation.toLowerCase().contains(searchQuery) ||
              s.deliveryLocation.toLowerCase().contains(searchQuery) ||
              (s.vehicleNumber?.toLowerCase().contains(searchQuery) ?? false) ||
              (s.driverName?.toLowerCase().contains(searchQuery) ?? false),
        )
        .toList();
  }

  Future<void> startShipment(String loadId) async {
    try {
      final now = Timestamp.now();

      await FirebaseFirestore.instance.collection('loads').doc(loadId).update({
        'status': LoadStatus.inProgress.name,
        'startedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'trackingUpdates': FieldValue.arrayUnion([
          {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'status': LoadStatus.inProgress.name,
            'location': 'نقطة البداية',
            'description': 'تم بدء الرحلة',
            'timestamp': now,
          },
        ]),
      });

      Get.snackbar(
        'نجح',
        'تم بدء الرحلة بنجاح',
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      print('Error starting shipment: $e');
      Get.snackbar(
        'خطأ',
        'فشل في بدء الرحلة',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<void> completeShipment(String loadId) async {
    try {
      final now = Timestamp.now();

      await FirebaseFirestore.instance.collection('loads').doc(loadId).update({
        'status': LoadStatus.completed.name,
        'completedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'trackingUpdates': FieldValue.arrayUnion([
          {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'status': LoadStatus.completed.name,
            'location': 'نقطة التسليم',
            'description': 'تم تسليم الشحنة بنجاح',
            'timestamp': now,
          },
        ]),
      });

      Get.snackbar(
        'نجح',
        'تم إكمال الرحلة بنجاح',
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      print('Error completing shipment: $e');
      Get.snackbar(
        'خطأ',
        'فشل في إكمال الرحلة',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<void> refreshShipments() async {
    await loadShipments();
  }

  Map<String, dynamic> getShipmentsStatistics() {
    return {
      'total_shipments': shipments.length,
      'completed_shipments': completedCount.value,
      'active_shipments': activeCount.value,
      'cancelled_shipments': shipments
          .where((s) => s.status == LoadStatus.cancelled)
          .length,
      'completion_rate': shipments.isEmpty
          ? 0.0
          : (completedCount.value / shipments.length) * 100,
      'total_earnings': totalEarnings.value,
      'average_rating': averageRating.value,
    };
  }
}
