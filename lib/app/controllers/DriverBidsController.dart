import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:async';

// Import your exact models
import '../models/DriverActivityModel.dart';
import '../models/LoadModel.dart';
import '../models/driver_model.dart';
import '../controllers/AuthController.dart';
import '../services/firestore_service.dart';

class DriverBidsController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  // Observable variables
  var allBids = <BidModel>[].obs;
  var pendingBids = <BidModel>[].obs;
  var acceptedBids = <BidModel>[].obs;
  var rejectedBids = <BidModel>[].obs;
  var cancelledBids = <BidModel>[].obs;

  var isLoading = false.obs;
  var isRefreshing = false.obs;
  var selectedTab = 0.obs;

  // Real-time streams
  StreamSubscription<List<BidModel>>? _allBidsStream;
  StreamSubscription<List<BidModel>>? _pendingBidsStream;
  StreamSubscription<List<BidModel>>? _acceptedBidsStream;

  // Statistics
  var totalBidsCount = 0.obs;
  var pendingBidsCount = 0.obs;
  var acceptedBidsCount = 0.obs;
  var rejectedBidsCount = 0.obs;
  var successRate = 0.0.obs;
  var averageBidAmount = 0.0.obs;

  // Filter variables
  var dateFilter = ''.obs;
  var statusFilter = ''.obs;
  var amountFilter = ''.obs;

  final List<String> dateFilterOptions = [
    'جميع الأوقات',
    'اليوم',
    'هذا الأسبوع',
    'هذا الشهر',
    'آخر 30 يوم',
  ];

  final List<String> statusFilterOptions = [
    'جميع الحالات',
    'قيد الانتظار',
    'مقبول',
    'مرفوض',
    'ملغي',
  ];

  final List<String> amountFilterOptions = [
    'جميع المبالغ',
    'أقل من 1,000 ريال',
    '1,000 - 5,000 ريال',
    '5,000 - 10,000 ريال',
    'أكثر من 10,000 ريال',
  ];

  @override
  void onInit() {
    super.onInit();
    _initializeStreams();
    _setupFilterListeners();
  }

  @override
  void onClose() {
    _disposeStreams();
    super.onClose();
  }

  void _initializeStreams() {
    final driver = _authController.currentDriver.value;
    if (driver == null) {
      _showError('يرجى تسجيل الدخول لعرض عروضك');
      return;
    }

    isLoading.value = true;

    // Stream all driver bids using your exact model
    _allBidsStream = FirestoreService.streamDriverBids(limit: 100)
        .listen(
          (bids) {
        allBids.value = bids;
        _categorizeAndUpdateBids(bids);
        _updateStatistics(bids);

        if (isLoading.value) {
          isLoading.value = false;
        }

        print('DriverBidsController: Received ${bids.length} total bids');
      },
      onError: (error) {
        isLoading.value = false;
        print('DriverBidsController: Error in all bids stream: $error');
        _showError('فشل في تحميل عروضك. يرجى المحاولة مرة أخرى.');
      },
    );

    // Stream pending bids for real-time updates
    _pendingBidsStream = FirestoreService.streamPendingBids()
        .listen(
          (bids) {
        pendingBids.value = bids;
        pendingBidsCount.value = bids.length;
        print('DriverBidsController: ${bids.length} pending bids');
      },
      onError: (error) {
        print('DriverBidsController: Error in pending bids stream: $error');
      },
    );

    // Stream accepted bids for active jobs
    _acceptedBidsStream = FirestoreService.streamAcceptedBids()
        .listen(
          (bids) {
        acceptedBids.value = bids;
        acceptedBidsCount.value = bids.length;
        print('DriverBidsController: ${bids.length} accepted bids');
      },
      onError: (error) {
        print('DriverBidsController: Error in accepted bids stream: $error');
      },
    );
  }

  void _categorizeAndUpdateBids(List<BidModel> bids) {
    pendingBids.value = bids.where((bid) => bid.status == BidStatus.pending).toList();
    acceptedBids.value = bids.where((bid) => bid.status == BidStatus.accepted).toList();
    rejectedBids.value = bids.where((bid) => bid.status == BidStatus.rejected).toList();
    cancelledBids.value = bids.where((bid) => bid.status == BidStatus.cancelled).toList();

    totalBidsCount.value = bids.length;
    pendingBidsCount.value = pendingBids.length;
    acceptedBidsCount.value = acceptedBids.length;
    rejectedBidsCount.value = rejectedBids.length;
  }

  void _updateStatistics(List<BidModel> bids) {
    if (bids.isEmpty) {
      successRate.value = 0.0;
      averageBidAmount.value = 0.0;
      return;
    }

    final acceptedCount = bids.where((bid) => bid.status == BidStatus.accepted).length;
    final completedBids = bids.where((bid) =>
    bid.status == BidStatus.accepted ||
        bid.status == BidStatus.rejected
    ).length;

    successRate.value = completedBids > 0 ? (acceptedCount / completedBids) * 100 : 0.0;

    final totalAmount = bids.fold(0.0, (sum, bid) => sum + bid.bidAmount);
    averageBidAmount.value = totalAmount / bids.length;
  }

  void _setupFilterListeners() {
    ever(dateFilter, (_) => applyFilters());
    ever(statusFilter, (_) => applyFilters());
    ever(amountFilter, (_) => applyFilters());
  }

  void _disposeStreams() {
    _allBidsStream?.cancel();
    _pendingBidsStream?.cancel();
    _acceptedBidsStream?.cancel();
  }

  Future<void> refreshBids() async {
    try {
      isRefreshing.value = true;

      // Reinitialize streams to get fresh data
      _disposeStreams();
      _initializeStreams();

      _showSuccess('تم تحديث العروض بنجاح');
    } catch (e) {
      print('DriverBidsController: Error refreshing bids: $e');
      _showError('فشل في تحديث العروض');
    } finally {
      isRefreshing.value = false;
    }
  }

  void applyFilters() {
    print('DriverBidsController: Applying filters - Date: ${dateFilter.value}, Status: ${statusFilter.value}, Amount: ${amountFilter.value}');
  }

  List<BidModel> getFilteredBids() {
    List<BidModel> filtered = List.from(allBids);

    // Status filter using your exact BidStatus enum
    if (statusFilter.value.isNotEmpty && statusFilter.value != 'جميع الحالات') {
      final status = _getStatusFromString(statusFilter.value);
      if (status != null) {
        filtered = filtered.where((bid) => bid.status == status).toList();
      }
    }

    // Date filter
    if (dateFilter.value.isNotEmpty && dateFilter.value != 'جميع الأوقات') {
      final now = DateTime.now();
      DateTime? filterDate;

      switch (dateFilter.value) {
        case 'اليوم':
          filterDate = DateTime(now.year, now.month, now.day);
          break;
        case 'هذا الأسبوع':
          filterDate = now.subtract(Duration(days: now.weekday - 1));
          break;
        case 'هذا الشهر':
          filterDate = DateTime(now.year, now.month, 1);
          break;
        case 'آخر 30 يوم':
          filterDate = now.subtract(const Duration(days: 30));
          break;
      }

      if (filterDate != null) {
        filtered = filtered.where((bid) => bid.createdAt.isAfter(filterDate!)).toList();
      }
    }

    // Amount filter
    if (amountFilter.value.isNotEmpty && amountFilter.value != 'جميع المبالغ') {
      filtered = filtered.where((bid) {
        switch (amountFilter.value) {
          case 'أقل من 1,000 ريال':
            return bid.bidAmount < 1000;
          case '1,000 - 5,000 ريال':
            return bid.bidAmount >= 1000 && bid.bidAmount <= 5000;
          case '5,000 - 10,000 ريال':
            return bid.bidAmount > 5000 && bid.bidAmount <= 10000;
          case 'أكثر من 10,000 ريال':
            return bid.bidAmount > 10000;
          default:
            return true;
        }
      }).toList();
    }

    // Sort by creation date (newest first)
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return filtered;
  }

  BidStatus? _getStatusFromString(String statusString) {
    switch (statusString) {
      case 'قيد الانتظار':
        return BidStatus.pending;
      case 'مقبول':
        return BidStatus.accepted;
      case 'مرفوض':
        return BidStatus.rejected;
      case 'ملغي':
        return BidStatus.cancelled;
      default:
        return null;
    }
  }

  // Bid actions using your exact service
  Future<bool> withdrawBid(BidModel bid) async {
    try {
      if (bid.status != BidStatus.pending) {
        _showError('يمكن فقط سحب العروض قيد الانتظار');
        return false;
      }

      final success = await FirestoreService.withdrawBid(bid.id);

      if (success) {
        _showSuccess('تم سحب العرض بنجاح');
        return true;
      } else {
        _showError('فشل في سحب العرض. يرجى المحاولة مرة أخرى.');
        return false;
      }
    } catch (e) {
      print('DriverBidsController: Error withdrawing bid: $e');
      _showError('فشل في سحب العرض: ${e.toString()}');
      return false;
    }
  }

  Future<void> viewBidDetails(BidModel bid) async {
    try {
      // Log activity for viewing bid details
      final driver = _authController.currentDriver.value;
      if (driver != null) {
        await FirestoreService.logDriverActivity(
          driver.firebaseUid,
          ActivityType.viewBid,
          'عرض تفاصيل العرض: ${bid.id}',
          metadata: {
            'bid_id': bid.id,
            'load_id': bid.loadId,
            'bid_amount': bid.bidAmount,
            'bid_status': bid.status.name,
          },
        );
      }

      // Navigate to bid details page
      Get.toNamed('/bid-details', arguments: {'bid': bid});
    } catch (e) {
      print('DriverBidsController: Error viewing bid details: $e');
    }
  }

  Future<void> viewLoadFromBid(BidModel bid) async {
    try {
      // Navigate to load details page
      Get.toNamed('/load-details', arguments: {'loadId': bid.loadId, 'fromBid': true});
    } catch (e) {
      print('DriverBidsController: Error viewing load from bid: $e');
    }
  }

  Future<void> contactLoadOwner(BidModel bid) async {
    try {
      _showInfo('ميزة التواصل مع صاحب الشحنة قريباً');
    } catch (e) {
      print('DriverBidsController: Error contacting load owner: $e');
    }
  }

  // Filter setters
  void setDateFilter(String? filter) {
    dateFilter.value = filter ?? '';
  }

  void setStatusFilter(String? filter) {
    statusFilter.value = filter ?? '';
  }

  void setAmountFilter(String? filter) {
    amountFilter.value = filter ?? '';
  }

  void clearFilters() {
    dateFilter.value = '';
    statusFilter.value = '';
    amountFilter.value = '';
    _showSuccess('تم مسح جميع الفلاتر');
  }

  // Tab management
  void setSelectedTab(int index) {
    selectedTab.value = index;
  }

  List<BidModel> getBidsByTab(int tabIndex) {
    switch (tabIndex) {
      case 0: // All
        return getFilteredBids();
      case 1: // Pending
        return pendingBids.where((bid) => _matchesFilters(bid)).toList();
      case 2: // Accepted
        return acceptedBids.where((bid) => _matchesFilters(bid)).toList();
      case 3: // Rejected
        return rejectedBids.where((bid) => _matchesFilters(bid)).toList();
      default:
        return [];
    }
  }

  bool _matchesFilters(BidModel bid) {
    // Apply date filter
    if (dateFilter.value.isNotEmpty && dateFilter.value != 'جميع الأوقات') {
      final now = DateTime.now();
      DateTime? filterDate;

      switch (dateFilter.value) {
        case 'اليوم':
          filterDate = DateTime(now.year, now.month, now.day);
          break;
        case 'هذا الأسبوع':
          filterDate = now.subtract(Duration(days: now.weekday - 1));
          break;
        case 'هذا الشهر':
          filterDate = DateTime(now.year, now.month, 1);
          break;
        case 'آخر 30 يوم':
          filterDate = now.subtract(const Duration(days: 30));
          break;
      }

      if (filterDate != null && bid.createdAt.isBefore(filterDate)) {
        return false;
      }
    }

    // Apply amount filter
    if (amountFilter.value.isNotEmpty && amountFilter.value != 'جميع المبالغ') {
      bool matchesAmount = false;
      switch (amountFilter.value) {
        case 'أقل من 1,000 ريال':
          matchesAmount = bid.bidAmount < 1000;
          break;
        case '1,000 - 5,000 ريال':
          matchesAmount = bid.bidAmount >= 1000 && bid.bidAmount <= 5000;
          break;
        case '5,000 - 10,000 ريال':
          matchesAmount = bid.bidAmount > 5000 && bid.bidAmount <= 10000;
          break;
        case 'أكثر من 10,000 ريال':
          matchesAmount = bid.bidAmount > 10000;
          break;
      }
      if (!matchesAmount) return false;
    }

    return true;
  }

  // Statistics and analytics
  Map<String, dynamic> getBidAnalytics() {
    final bids = allBids;
    if (bids.isEmpty) {
      return {
        'totalBids': 0,
        'averageAmount': 0.0,
        'successRate': 0.0,
        'mostCommonStatus': 'لا يوجد',
        'weeklyTrend': <String, int>{},
        'monthlyEarnings': 0.0,
      };
    }

    final acceptedBids = bids.where((bid) => bid.status == BidStatus.accepted);
    final monthlyEarnings = acceptedBids
        .where((bid) => bid.createdAt.isAfter(DateTime.now().subtract(const Duration(days: 30))))
        .fold(0.0, (sum, bid) => sum + bid.bidAmount);

    // Weekly trend (last 7 days)
    final weeklyTrend = <String, int>{};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayKey = '${date.day}/${date.month}';
      final dayBids = bids.where((bid) =>
      bid.createdAt.day == date.day &&
          bid.createdAt.month == date.month &&
          bid.createdAt.year == date.year
      ).length;
      weeklyTrend[dayKey] = dayBids;
    }

    // Most common status
    final statusCounts = <String, int>{};
    for (final bid in bids) {
      final status = _getStatusDisplayName(bid.status);
      statusCounts[status] = (statusCounts[status] ?? 0) + 1;
    }
    final mostCommonStatus = statusCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    return {
      'totalBids': bids.length,
      'averageAmount': averageBidAmount.value,
      'successRate': successRate.value,
      'mostCommonStatus': mostCommonStatus,
      'weeklyTrend': weeklyTrend,
      'monthlyEarnings': monthlyEarnings,
    };
  }

  // Utility methods using your exact BidStatus enum
  String getBidStatusText(BidStatus status) {
    return _getStatusDisplayName(status);
  }

  String _getStatusDisplayName(BidStatus status) {
    switch (status) {
      case BidStatus.pending:
        return 'قيد الانتظار';
      case BidStatus.accepted:
        return 'مقبول';
      case BidStatus.rejected:
        return 'مرفوض';
      case BidStatus.cancelled:
        return 'ملغي';
      case BidStatus.expired:
        return 'منتهي الصلاحية';

      default:
        return 'غير معروف';
    }
  }

  Color getBidStatusColor(BidStatus status) {
    switch (status) {
      case BidStatus.pending:
        return Colors.orange;
      case BidStatus.accepted:
        return Colors.green;
      case BidStatus.rejected:
        return Colors.red;
      case BidStatus.cancelled:
        return Colors.grey;
      case BidStatus.expired:
        return Colors.brown;

      default:
        return Colors.grey;
    }
  }

  IconData getBidStatusIcon(BidStatus status) {
    switch (status) {
      case BidStatus.pending:
        return Icons.access_time;
      case BidStatus.accepted:
        return Icons.check_circle;
      case BidStatus.rejected:
        return Icons.cancel;
      case BidStatus.cancelled:
        return Icons.remove_circle;
      case BidStatus.expired:
        return Icons.timer_off;

      default:
        return Icons.help;
    }
  }

  String formatCurrency(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K دينار';
    }
    return '${amount.toStringAsFixed(0)} دينار';
  }

  String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'اليوم ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String getTimeUntilResponse(BidModel bid) {
    if (bid.status != BidStatus.pending) return '';

    final hoursElapsed = DateTime.now().difference(bid.createdAt).inHours;
    if (hoursElapsed < 24) {
      return 'يُتوقع الرد خلال ${24 - hoursElapsed} ساعة';
    }
    return 'تأخر في الرد';
  }

  // UI helper methods with Arabic messages
  void _showSuccess(String message) {
    Get.snackbar(
      'نجح',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red[100],
      colorText: Colors.red[800],
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.error, color: Colors.red),
    );
  }

  void _showInfo(String message) {
    Get.snackbar(
      'معلومات',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.blue[100],
      colorText: Colors.blue[800],
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      icon: const Icon(Icons.info, color: Colors.blue),
    );
  }
}