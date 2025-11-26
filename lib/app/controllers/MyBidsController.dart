import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/DriverActivityModel.dart';
import '../models/LoadModel.dart';
import '../controllers/AuthController.dart';
import '../services/firestore_service.dart';

enum BidStatusFilter { all, pending, accepted, rejected }

class MyBidsController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  var myBids = <BidModel>[].obs;
  var filteredBids = <BidModel>[].obs;
  var isLoading = false.obs;
  var isRefreshing = false.obs;
  var selectedStatus = BidStatusFilter.all.obs;

  @override
  void onInit() {
    super.onInit();
    loadMyBids(); // إضافة هذا السطر لتحميل البيانات عند البدء
    _setupRealTimeUpdates();
    ever(selectedStatus, (_) => applyStatusFilter());
  }

  void _setupRealTimeUpdates() {
    final driver = _authController.currentDriver.value;
    if (driver != null) {
      FirestoreService.driverBidsStream(driver.firebaseUid).listen(
            (bids) {
          myBids.value = bids;
          applyStatusFilter();
        },
        onError: (error) {
          print('Stream error: $error');
          _showError('فشل في تحديث البيانات تلقائياً');
        },
      );
    }
  }

  Future<void> loadMyBids() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        print('No driver logged in');
        return;
      }

      isLoading.value = true;
      print('Loading bids for driver: ${driver.firebaseUid}');

      final bids = await FirestoreService.getDriverBids(driver.firebaseUid, limit: 100);

      print('Loaded ${bids.length} bids');
      myBids.value = bids;
      applyStatusFilter();
    } catch (e) {
      print('Error loading bids: $e');
      _showError('فشل في تحميل العروض. يرجى المحاولة مرة أخرى.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshBids() async {
    try {
      isRefreshing.value = true;
      await loadMyBids();
    } catch (e) {
      _showError('فشل في تحديث العروض');
    } finally {
      isRefreshing.value = false;
    }
  }

  void setStatusFilter(BidStatusFilter status) {
    selectedStatus.value = status;
  }

  void applyStatusFilter() {
    List<BidModel> filtered = List.from(myBids);

    switch (selectedStatus.value) {
      case BidStatusFilter.pending:
        filtered = filtered.where((bid) => bid.status == BidStatus.pending).toList();
        break;
      case BidStatusFilter.accepted:
        filtered = filtered.where((bid) => bid.status == BidStatus.accepted).toList();
        break;
      case BidStatusFilter.rejected:
        filtered = filtered.where((bid) =>
        bid.status == BidStatus.rejected ||
            bid.status == BidStatus.expired ||
            bid.status == BidStatus.cancelled).toList();
        break;
      case BidStatusFilter.all:
      default:
        break;
    }

    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    filteredBids.value = filtered;
  }

  Future<bool> updateBid(String bidId, double newAmount, String notes) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      final bidIndex = myBids.indexWhere((bid) => bid.id == bidId);
      if (bidIndex == -1) {
        _showError('لم يتم العثور على العرض');
        return false;
      }

      final originalBid = myBids[bidIndex];

      if (originalBid.status != BidStatus.pending) {
        _showError('لا يمكن تعديل هذا العرض');
        return false;
      }

      final updatedBid = originalBid.copyWith(
        bidAmount: newAmount,
        notes: notes.isNotEmpty ? notes : null,
      );

      final success = await FirestoreService.updateBidStatus(bidId, BidStatus.pending);

      if (success) {
        myBids[bidIndex] = updatedBid;
        applyStatusFilter();

        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.bidUpdate,
          'تم تحديث عرض للشحنة',
          metadata: {
            'bid_id': bidId,
            'old_amount': originalBid.bidAmount,
            'new_amount': newAmount,
          },
        );

        _showSuccess('تم تحديث العرض بنجاح');
        return true;
      } else {
        _showError('فشل في تحديث العرض');
        return false;
      }
    } catch (e) {
      _showError('فشل في تحديث العرض. يرجى المحاولة مرة أخرى.');
      return false;
    }
  }

  Future<bool> cancelBid(String bidId) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) {
        _showError('يجب تسجيل الدخول أولاً');
        return false;
      }

      final bidIndex = myBids.indexWhere((bid) => bid.id == bidId);
      if (bidIndex == -1) {
        _showError('لم يتم العثور على العرض');
        return false;
      }

      final bid = myBids[bidIndex];

      if (bid.status != BidStatus.pending) {
        _showError('لا يمكن إلغاء هذا العرض');
        return false;
      }

      final success = await FirestoreService.withdrawBid(bidId);

      if (success) {
        myBids[bidIndex] = bid.copyWith(status: BidStatus.cancelled);
        applyStatusFilter();

        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.bidCancellation,
          'تم إلغاء عرض للشحنة',
          metadata: {'bid_id': bidId, 'load_id': bid.loadId},
        );

        _showSuccess('تم إلغاء العرض بنجاح');
        return true;
      } else {
        _showError('فشل في إلغاء العرض');
        return false;
      }
    } catch (e) {
      _showError('فشل في إلغاء العرض. يرجى المحاولة مرة أخرى.');
      return false;
    }
  }

  Future<LoadModel?> getLoadForBid(String loadId) async {
    try {
      return await FirestoreService.getLoad(loadId);
    } catch (e) {
      return null;
    }
  }

  Future<void> viewBidDetails(BidModel bid) async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.viewBid,
          'تم عرض تفاصيل العرض',
          metadata: {'bid_id': bid.id, 'load_id': bid.loadId},
        );
      }
      Get.toNamed('/bid-details', arguments: {'bid': bid});
    } catch (e) {
      // Silent error
    }
  }

  Future<Map<String, dynamic>?> getBidStatistics() async {
    try {
      final driver = _authController.currentDriver.value;
      if (driver == null) return null;
      return await FirestoreService.getDriverStatistics(driver.firebaseUid);
    } catch (e) {
      return null;
    }
  }

  int get totalBids => myBids.length;
  int get pendingBids => myBids.where((bid) => bid.status == BidStatus.pending).length;
  int get acceptedBids => myBids.where((bid) => bid.status == BidStatus.accepted).length;
  int get rejectedBids => myBids.where((bid) =>
  bid.status == BidStatus.rejected ||
      bid.status == BidStatus.expired ||
      bid.status == BidStatus.cancelled).length;

  double get acceptanceRate => totalBids == 0 ? 0.0 : (acceptedBids / totalBids) * 100;
  double get averageBidAmount => myBids.isEmpty ? 0.0 : myBids.fold(0.0, (sum, bid) => sum + bid.bidAmount) / myBids.length;
  double get totalPotentialEarnings => myBids.where((bid) => bid.status == BidStatus.accepted).fold(0.0, (sum, bid) => sum + bid.bidAmount);

  Map<BidStatus, int> get bidStatusDistribution {
    final distribution = <BidStatus, int>{};
    for (final bid in myBids) {
      distribution[bid.status] = (distribution[bid.status] ?? 0) + 1;
    }
    return distribution;
  }

  List<BidModel> get recentBids {
    final recent = List<BidModel>.from(myBids);
    recent.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return recent.take(5).toList();
  }

  BidModel? get highestBid => myBids.isEmpty ? null : myBids.reduce((a, b) => a.bidAmount > b.bidAmount ? a : b);

  BidModel? get latestAcceptedBid {
    final acceptedBids = myBids.where((bid) => bid.status == BidStatus.accepted).toList();
    if (acceptedBids.isEmpty) return null;
    acceptedBids.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return acceptedBids.first;
  }

  List<BidModel> getBidsByStatus(BidStatus status) => myBids.where((bid) => bid.status == status).toList();
  List<BidModel> getBidsByDateRange(DateTime start, DateTime end) => myBids.where((bid) => bid.createdAt.isAfter(start) && bid.createdAt.isBefore(end)).toList();
  List<BidModel> getBidsByAmountRange(double minAmount, double maxAmount) => myBids.where((bid) => bid.bidAmount >= minAmount && bid.bidAmount <= maxAmount).toList();

  List<BidModel> searchBids(String query) {
    final searchQuery = query.toLowerCase();
    return myBids.where((bid) =>
    bid.loadId.toLowerCase().contains(searchQuery) ||
        (bid.notes?.toLowerCase().contains(searchQuery) ?? false) ||
        bid.vehicleType.toLowerCase().contains(searchQuery)).toList();
  }

  Map<String, dynamic> exportBidData() {
    return {
      'totalBids': totalBids,
      'pendingBids': pendingBids,
      'acceptedBids': acceptedBids,
      'rejectedBids': rejectedBids,
      'acceptanceRate': acceptanceRate,
      'averageBidAmount': averageBidAmount,
      'totalPotentialEarnings': totalPotentialEarnings,
      'statusDistribution': bidStatusDistribution.map((key, value) => MapEntry(key.name, value)),
      'exportDate': DateTime.now().toIso8601String(),
    };
  }

  void _showSuccess(String message) {
    Get.snackbar('نجح', message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        icon: const Icon(Icons.check_circle, color: Colors.green));
  }

  void _showError(String message) {
    Get.snackbar('خطأ', message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[800],
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        icon: const Icon(Icons.error, color: Colors.red));
  }

  @override
  void onClose() {
    super.onClose();
  }
}