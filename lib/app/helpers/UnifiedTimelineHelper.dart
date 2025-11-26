import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Unified Timeline Helper for both LoadDetailsView and ShipmentDetailsView
/// This ensures consistent status progression and timeline events across user and driver interfaces
class UnifiedTimelineHelper {

  /// Unified ShipmentStatus enum that works for both views
  static const Map<ShipmentStatus, ShipmentStatusInfo> statusInfo = {
    ShipmentStatus.pending: ShipmentStatusInfo(
      displayName: 'Pending',
      progress: 0.0,
      icon: Icons.schedule,
      color: Colors.orange,
      description: 'Waiting for confirmation',
    ),
    ShipmentStatus.confirmed: ShipmentStatusInfo(
      displayName: 'Confirmed',
      progress: 0.1,
      icon: Icons.check_circle_outline,
      color: Colors.blue,
      description: 'Shipment confirmed and ready',
    ),
    ShipmentStatus.accepted: ShipmentStatusInfo(
      displayName: 'Accepted',
      progress: 0.2,
      icon: Icons.handshake,
      color: Colors.purple,
      description: 'Transport partner assigned',
    ),
    ShipmentStatus.pickup: ShipmentStatusInfo(
      displayName: 'Pickup Scheduled',
      progress: 0.3,
      icon: Icons.event,
      color: Colors.indigo,
      description: 'Pickup scheduled and driver en route',
    ),
    ShipmentStatus.pickedUp: ShipmentStatusInfo(
      displayName: 'Picked Up',
      progress: 0.4,
      icon: Icons.inventory_2,
      color: Colors.teal,
      description: 'Load collected from origin',
    ),
    ShipmentStatus.loaded: ShipmentStatusInfo(
      displayName: 'Loaded',
      progress: 0.5,
      icon: Icons.local_shipping,
      color: Colors.cyan,
      description: 'Load secured and ready for transport',
    ),
    ShipmentStatus.inTransit: ShipmentStatusInfo(
      displayName: 'In Transit',
      progress: 0.7,
      icon: Icons.route,
      color: Colors.blue,
      description: 'En route to destination',
    ),
    ShipmentStatus.delivered: ShipmentStatusInfo(
      displayName: 'Delivered',
      progress: 0.9,
      icon: Icons.location_on,
      color: Colors.green,
      description: 'Delivered to destination',
    ),
    ShipmentStatus.completed: ShipmentStatusInfo(
      displayName: 'Completed',
      progress: 1.0,
      icon: Icons.check_circle,
      color: Colors.green,
      description: 'Shipment completed successfully',
    ),
    ShipmentStatus.cancelled: ShipmentStatusInfo(
      displayName: 'Cancelled',
      progress: 0.0,
      icon: Icons.cancel,
      color: Colors.red,
      description: 'Shipment cancelled',
    ),
  };

  /// Generate unified timeline events for both views
  static List<TimelineEvent> generateTimelineEvents({
    required ShipmentStatus currentStatus,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? pickupDate,
    DateTime? deliveryDate,
    List<TrackingUpdate>? customUpdates,
    String? driverName,
    double? bidAmount,
    int? bidsCount,
  }) {
    final events = <TimelineEvent>[];
    final now = DateTime.now();

    // Posted/Created
    events.add(TimelineEvent(
      title: 'Load Posted & Published',
      description: 'Load requirements posted and made available to transporters for bidding. All specifications verified and approved.',
      time: createdAt,
      status: ShipmentStatus.pending,
      completed: true,
      icon: Icons.post_add,
      isUserView: true,
    ));

    // Bidding phase
    if (_isStatusReached(currentStatus, ShipmentStatus.confirmed)) {
      events.add(TimelineEvent(
        title: 'Bidding Phase Started',
        description: 'Transport partners can now submit competitive bids. ${bidsCount ?? 0} bids received so far.',
        time: createdAt.add(const Duration(minutes: 30)),
        status: ShipmentStatus.confirmed,
        completed: true,
        icon: Icons.gavel,
        isUserView: true,
      ));
    }

    // Transport assigned/accepted
    if (_isStatusReached(currentStatus, ShipmentStatus.accepted)) {
      events.add(TimelineEvent(
        title: 'Transport Partner Assigned',
        description: bidAmount != null && driverName != null
            ? 'Winning bid of ₹${bidAmount.toStringAsFixed(0)} accepted from $driverName. Driver and vehicle confirmed.'
            : 'Transport partner assigned and confirmed.',
        time: updatedAt ?? createdAt.add(const Duration(hours: 1)),
        status: ShipmentStatus.accepted,
        completed: true,
        icon: Icons.handshake,
        isUserView: true,
      ));
    }

    // Pickup scheduled
    if (_isStatusReached(currentStatus, ShipmentStatus.pickup)) {
      events.add(TimelineEvent(
        title: 'Pickup Scheduled',
        description: 'Driver dispatched to pickup location. Estimated arrival time communicated to shipper.',
        time: pickupDate?.subtract(const Duration(hours: 2)) ??
            (updatedAt ?? createdAt).add(const Duration(hours: 2)),
        status: ShipmentStatus.pickup,
        completed: _isStatusReached(currentStatus, ShipmentStatus.pickedUp),
        icon: Icons.schedule,
        isUserView: true,
      ));
    }

    // Load collected/picked up
    if (_isStatusReached(currentStatus, ShipmentStatus.pickedUp)) {
      events.add(TimelineEvent(
        title: 'Load Collected & Secured',
        description: 'Load successfully picked up from origin. Vehicle loaded and secured. Transport documentation verified.',
        time: pickupDate ?? (updatedAt ?? createdAt).add(const Duration(hours: 3)),
        status: ShipmentStatus.pickedUp,
        completed: true,
        icon: Icons.inventory_2,
        isUserView: true,
      ));
    }

    // Loaded and secured
    if (_isStatusReached(currentStatus, ShipmentStatus.loaded)) {
      events.add(TimelineEvent(
        title: 'Load Secured for Transport',
        description: 'All items properly loaded and secured in vehicle. Final safety checks completed. Ready for departure.',
        time: (pickupDate ?? updatedAt ?? createdAt).add(const Duration(minutes: 30)),
        status: ShipmentStatus.loaded,
        completed: true,
        icon: Icons.security,
        isUserView: true,
      ));
    }

    // In transit
    if (_isStatusReached(currentStatus, ShipmentStatus.inTransit)) {
      events.add(TimelineEvent(
        title: 'In Transit to Destination',
        description: 'Vehicle en route to delivery location. Real-time tracking active. ETA: ${deliveryDate != null ? DateFormat('HH:mm').format(deliveryDate) : 'Calculating...'}',
        time: (pickupDate ?? updatedAt ?? createdAt).add(const Duration(hours: 1)),
        status: ShipmentStatus.inTransit,
        completed: true,
        icon: Icons.local_shipping,
        isUserView: true,
      ));
    }

    // Delivered
    if (_isStatusReached(currentStatus, ShipmentStatus.delivered)) {
      events.add(TimelineEvent(
        title: 'Successfully Delivered',
        description: 'Load delivered to destination. Delivery confirmation received. Digital proof of delivery captured.',
        time: deliveryDate ?? (updatedAt ?? createdAt).add(const Duration(hours: 12)),
        status: ShipmentStatus.delivered,
        completed: true,
        icon: Icons.check_circle,
        isUserView: true,
      ));
    }

    // Completed
    if (_isStatusReached(currentStatus, ShipmentStatus.completed)) {
      events.add(TimelineEvent(
        title: 'Shipment Completed',
        description: 'Transaction completed successfully. Payment processed. Thank you for using our service.',
        time: (deliveryDate ?? updatedAt ?? createdAt).add(const Duration(hours: 1)),
        status: ShipmentStatus.completed,
        completed: true,
        icon: Icons.payment,
        isUserView: true,
      ));
    }

    // Add custom tracking updates if provided
    if (customUpdates != null && customUpdates.isNotEmpty) {
      for (final update in customUpdates) {
        events.add(TimelineEvent(
          title: update.description,
          description: 'Location: ${update.location}',
          time: update.timestamp,
          status: update.status ?? currentStatus,
          completed: true,
          icon: Icons.location_on,
          isUserView: false, // These are driver updates
          isCustomUpdate: true,
        ));
      }
    }

    // Sort events by time
    events.sort((a, b) => a.time.compareTo(b.time));

    return events;
  }

  /// Calculate progress percentage for any status
  static double calculateProgress(ShipmentStatus status) {
    return statusInfo[status]?.progress ?? 0.0;
  }

  /// Get status color
  static Color getStatusColor(ShipmentStatus status) {
    return statusInfo[status]?.color ?? Colors.grey;
  }

  /// Get status icon
  static IconData getStatusIcon(ShipmentStatus status) {
    return statusInfo[status]?.icon ?? Icons.help;
  }

  /// Get status display name
  static String getStatusDisplayName(ShipmentStatus status) {
    return statusInfo[status]?.displayName ?? 'Unknown';
  }

  /// Get status description
  static String getStatusDescription(ShipmentStatus status) {
    return statusInfo[status]?.description ?? '';
  }

  /// Check if a status has been reached in the progression
  static bool _isStatusReached(ShipmentStatus current, ShipmentStatus target) {
    if (current == ShipmentStatus.cancelled) return false;

    final currentProgress = calculateProgress(current);
    final targetProgress = calculateProgress(target);

    return currentProgress >= targetProgress;
  }

  /// Get next expected status
  static ShipmentStatus? getNextStatus(ShipmentStatus current) {
    final statusOrder = [
      ShipmentStatus.pending,
      ShipmentStatus.confirmed,
      ShipmentStatus.accepted,
      ShipmentStatus.pickup,
      ShipmentStatus.pickedUp,
      ShipmentStatus.loaded,
      ShipmentStatus.inTransit,
      ShipmentStatus.delivered,
      ShipmentStatus.completed,
    ];

    final currentIndex = statusOrder.indexOf(current);
    if (currentIndex >= 0 && currentIndex < statusOrder.length - 1) {
      return statusOrder[currentIndex + 1];
    }

    return null;
  }

  /// Format time for timeline display
  static String formatTimelineDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return 'Today ${DateFormat('HH:mm').format(dateTime)}';
    } else if (difference.inDays == 1) {
      return 'Yesterday ${DateFormat('HH:mm').format(dateTime)}';
    } else if (difference.inDays < 7) {
      return DateFormat('EEEE HH:mm').format(dateTime);
    } else {
      return DateFormat('MMM dd, yyyy - HH:mm').format(dateTime);
    }
  }

  /// Generate driver-specific timeline events
  static List<TimelineEvent> generateDriverTimelineEvents({
    required ShipmentStatus currentStatus,
    required DateTime createdAt,
    DateTime? assignedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    List<TrackingUpdate>? driverUpdates,
  }) {
    final events = <TimelineEvent>[];

    // Assignment
    events.add(TimelineEvent(
      title: 'Shipment Assigned',
      description: 'You have been assigned to this shipment. Please review the details and prepare for pickup.',
      time: assignedAt ?? createdAt,
      status: ShipmentStatus.accepted,
      completed: true,
      icon: Icons.assignment,
      isUserView: false,
    ));

    // Started
    if (_isStatusReached(currentStatus, ShipmentStatus.inTransit)) {
      events.add(TimelineEvent(
        title: 'Journey Started',
        description: 'You started the shipment journey. Safe driving!',
        time: startedAt ?? createdAt.add(const Duration(hours: 1)),
        status: ShipmentStatus.inTransit,
        completed: true,
        icon: Icons.play_arrow,
        isUserView: false,
      ));
    }

    // Completed
    if (_isStatusReached(currentStatus, ShipmentStatus.completed)) {
      events.add(TimelineEvent(
        title: 'Shipment Completed',
        description: 'Shipment delivered successfully. Great job!',
        time: completedAt ?? createdAt.add(const Duration(hours: 6)),
        status: ShipmentStatus.completed,
        completed: true,
        icon: Icons.flag,
        isUserView: false,
      ));
    }

    // Add driver updates
    if (driverUpdates != null) {
      for (final update in driverUpdates) {
        events.add(TimelineEvent(
          title: update.description,
          description: update.location,
          time: update.timestamp,
          status: update.status ?? currentStatus,
          completed: true,
          icon: Icons.location_on,
          isUserView: false,
          isCustomUpdate: true,
        ));
      }
    }

    events.sort((a, b) => a.time.compareTo(b.time));
    return events;
  }

  /// Widget builder for timeline item
  static Widget buildTimelineItem({
    required TimelineEvent event,
    required bool isLast,
    required ThemeData theme,
    bool showUserView = true,
  }) {
    final color = event.completed ? getStatusColor(event.status) : Colors.grey[400]!;
    final isCustom = event.isCustomUpdate;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: event.completed ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ] : null,
              ),
              child: Icon(
                event.icon,
                color: Colors.white,
                size: 20,
              ),
            ),
            if (!isLast)
              Container(
                width: 3,
                height: 50,
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: event.completed
                  ? theme.colorScheme.primaryContainer.withOpacity(0.1)
                  : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: event.completed
                    ? theme.colorScheme.primaryContainer.withOpacity(0.3)
                    : Colors.grey[300]!,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        event.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: event.completed ? theme.colorScheme.onSurface : Colors.grey[600],
                        ),
                      ),
                    ),
                    if (!isCustom)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: event.completed ? Colors.green[100] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          getStatusDisplayName(event.status),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: event.completed ? Colors.green[700] : Colors.grey[600],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  event.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      event.completed
                          ? formatTimelineDateTime(event.time)
                          : 'Expected: ${DateFormat('MMM dd, HH:mm').format(event.time)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                        fontWeight: event.completed ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                    if (event.completed) ...[
                      const SizedBox(width: 12),
                      Icon(
                        Icons.check_circle,
                        size: 14,
                        color: Colors.green[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Completed',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Data classes
class ShipmentStatusInfo {
  final String displayName;
  final double progress;
  final IconData icon;
  final Color color;
  final String description;

  const ShipmentStatusInfo({
    required this.displayName,
    required this.progress,
    required this.icon,
    required this.color,
    required this.description,
  });
}

class TimelineEvent {
  final String title;
  final String description;
  final DateTime time;
  final ShipmentStatus status;
  final bool completed;
  final IconData icon;
  final bool isUserView;
  final bool isCustomUpdate;

  const TimelineEvent({
    required this.title,
    required this.description,
    required this.time,
    required this.status,
    required this.completed,
    required this.icon,
    required this.isUserView,
    this.isCustomUpdate = false,
  });
}

/// Mock classes for TrackingUpdate to maintain compatibility
class TrackingUpdate {
  final String description;
  final String location;
  final DateTime timestamp;
  final ShipmentStatus? status;

  const TrackingUpdate({
    required this.description,
    required this.location,
    required this.timestamp,
    this.status,
  });
}

/// Updated ShipmentStatus enum with all statuses
enum ShipmentStatus {
  pending,
  confirmed,
  pickedUp,
  inTransit,
  delivered,
  pickup,
  loaded,
  accepted,
  completed,
  cancelled, assigned, inProgress;

  String get displayName {
    return UnifiedTimelineHelper.getStatusDisplayName(this);
  }
}