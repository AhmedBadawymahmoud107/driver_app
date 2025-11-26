// simplified_activity_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityModel {
  final String id;
  final String driverId;
  final ActivityType type;
  final String description;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  ActivityModel({
    required this.id,
    required this.driverId,
    required this.type,
    required this.description,
    required this.timestamp,
    this.metadata,
  });

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] ?? '',
      driverId: map['driverId'] ?? '',
      type: ActivityType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ActivityType.other,
      ),
      description: map['description'] ?? '',
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.parse(map['timestamp']),
      metadata: map['metadata'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverId': driverId,
      'type': type.name,
      'description': description,
      'timestamp': Timestamp.fromDate(timestamp),
      'metadata': metadata,
    };
  }

  ActivityModel copyWith({
    String? id,
    String? driverId,
    ActivityType? type,
    String? description,
    DateTime? timestamp,
    Map<String, dynamic>? metadata,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      type: type ?? this.type,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      metadata: metadata ?? this.metadata,
    );
  }

  // Helper methods
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  @override
  String toString() =>
      'ActivityModel(id: $id, type: $type, description: $description)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ActivityModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

enum ActivityType {
  login,
  logout,
  statusChange,
  shipmentComplete,
  profileUpdate,
  vehicleAdd,
  shipmentStart,
  bidSubmitted,
  bidAccepted,
  bidRejected,
  loadCompleted,
  earningsReceived,
  other,
  documentUpload,
  appOpen,
  bidWithdrawal,
  viewLoad,
  tripProgress,
  emergency,
  statusUpdate,
  vehicleAdded,
  bidSubmission,
  bidCancellation,
  bidUpdate,
  viewBid,
  tripStart,
  tripCancellation,
  tripCompletion,
}

extension ActivityTypeExtension on ActivityType {
  String get displayName {
    switch (this) {
      case ActivityType.login:
        return 'Login';
      case ActivityType.logout:
        return 'Logout';
      case ActivityType.statusChange:
        return 'Status Change';
      case ActivityType.profileUpdate:
        return 'Profile Update';
      case ActivityType.vehicleAdd:
        return 'Vehicle Added';
      case ActivityType.bidSubmitted:
        return 'Bid Submitted';
      case ActivityType.bidAccepted:
        return 'Bid Accepted';
      case ActivityType.bidRejected:
        return 'Bid Rejected';
      case ActivityType.loadCompleted:
        return 'Load Completed';
      case ActivityType.earningsReceived:
        return 'Earnings Received';
      case ActivityType.other:
        return 'Other';
      case ActivityType.documentUpload:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.viewLoad:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.bidSubmission:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.bidCancellation:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.bidUpdate:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.viewBid:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.tripProgress:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.tripStart:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.tripCancellation:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.tripCompletion:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.appOpen:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.emergency:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.statusUpdate:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.bidWithdrawal:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.vehicleAdded:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.shipmentComplete:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.shipmentStart:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  String get icon {
    switch (this) {
      case ActivityType.login:
        return '🔑';
      case ActivityType.logout:
        return '🚪';
      case ActivityType.statusChange:
        return '🔄';
      case ActivityType.profileUpdate:
        return '👤';
      case ActivityType.vehicleAdd:
        return '🚛';
      case ActivityType.bidSubmitted:
        return '💰';
      case ActivityType.bidAccepted:
        return '✅';
      case ActivityType.bidRejected:
        return '❌';
      case ActivityType.loadCompleted:
        return '🎯';
      case ActivityType.earningsReceived:
        return '💵';
      case ActivityType.other:
        return 'ℹ️';
      case ActivityType.documentUpload:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.viewLoad:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.bidSubmission:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.bidCancellation:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.bidUpdate:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.viewBid:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.tripProgress:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.tripStart:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.tripCancellation:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.tripCompletion:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.appOpen:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.emergency:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.statusUpdate:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.bidWithdrawal:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.vehicleAdded:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.shipmentComplete:
        // TODO: Handle this case.
        throw UnimplementedError();
      case ActivityType.shipmentStart:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }
}
