// lib/app/models/ship.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../helpers/UnifiedTimelineHelper.dart';
import 'shipment_enums.dart'; // Import enums from single source

class ShipmentModel {
  final String id;
  final String loadId;
  final String transporterId;
  final String userId;
  final String driverName;
  final String driverPhone;
  final String? driverPhotoUrl;
  final String vehicleType;
  final String vehicleNumber;
  final String pickupLocation;
  final String deliveryLocation;
  final double totalAmount;
  final ShipmentStatus status;
  final PaymentStatus paymentStatus;
  final DateTime createdAt;
  late final DateTime updatedAt;
  final DateTime? estimatedPickup;
  final DateTime? estimatedDelivery;
  final List<TrackingUpdate> trackingUpdates;
  final List<String> documents;
  final String notes;

  ShipmentModel({
    required this.id,
    required this.loadId,
    required this.transporterId,
    required this.userId,
    required this.driverName,
    required this.driverPhone,
    this.driverPhotoUrl,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.pickupLocation,
    required this.deliveryLocation,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    this.estimatedPickup,
    this.estimatedDelivery,
    this.trackingUpdates = const [],
    this.documents = const [],
    this.notes = '',
  });

  factory ShipmentModel.fromMap(Map<String, dynamic> map) {
    return ShipmentModel(
      id: map['id'] ?? '',
      loadId: map['loadId'] ?? '',
      transporterId: map['transporterId'] ?? '',
      userId: map['userId'] ?? '',
      driverName: map['driverName'] ?? '',
      driverPhone: map['driverPhone'] ?? '',
      driverPhotoUrl: map['driverPhotoUrl'],
      vehicleType: map['vehicleType'] ?? '',
      vehicleNumber: map['vehicleNumber'] ?? '',
      pickupLocation: map['pickupLocation'] ?? '',
      deliveryLocation: map['deliveryLocation'] ?? '',
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      status: ShipmentStatus.values.firstWhere(
            (e) => e.name == map['status'],
        orElse: () => ShipmentStatus.pending,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
            (e) => e.name == map['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      ),
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.parse(map['updatedAt']),
      estimatedPickup: map['estimatedPickup'] != null
          ? (map['estimatedPickup'] is Timestamp
          ? (map['estimatedPickup'] as Timestamp).toDate()
          : DateTime.parse(map['estimatedPickup']))
          : null,
      estimatedDelivery: map['estimatedDelivery'] != null
          ? (map['estimatedDelivery'] is Timestamp
          ? (map['estimatedDelivery'] as Timestamp).toDate()
          : DateTime.parse(map['estimatedDelivery']))
          : null,
      trackingUpdates: map['trackingUpdates'] != null
          ? (map['trackingUpdates'] as List)
          .map((e) => TrackingUpdate.fromMap(e))
          .toList()
          : [],
      documents: map['documents'] != null ? List<String>.from(map['documents']) : [],
      notes: map['notes'] ?? '',
    );
  }

  get transporterRating => null;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loadId': loadId,
      'transporterId': transporterId,
      'userId': userId,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'driverPhotoUrl': driverPhotoUrl,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'pickupLocation': pickupLocation,
      'deliveryLocation': deliveryLocation,
      'totalAmount': totalAmount,
      'status': status.name,
      'paymentStatus': paymentStatus.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'estimatedPickup': estimatedPickup != null ? Timestamp.fromDate(estimatedPickup!) : null,
      'estimatedDelivery': estimatedDelivery != null ? Timestamp.fromDate(estimatedDelivery!) : null,
      'trackingUpdates': trackingUpdates.map((e) => e.toMap()).toList(),
      'documents': documents,
      'notes': notes,
    };
  }

  copyWith({required ShipmentStatus status, required List<TrackingUpdate> trackingUpdates, required DateTime updatedAt, required String cancellationReason}) {}
}

class TrackingUpdate {
  final String id;
  final ShipmentStatus? status;
  final String location;
  final String description;
  final DateTime timestamp;
  final String? imageUrl;

  TrackingUpdate({
    required this.id,
    this.status,
    required this.location,
    required this.description,
    required this.timestamp,
    this.imageUrl,
  });

  factory TrackingUpdate.fromMap(Map<String, dynamic> map) {
    return TrackingUpdate(
      id: map['id'] ?? '',
      status: map['status'] != null
          ? ShipmentStatus.values.firstWhere(
            (e) => e.name == map['status'],
        orElse: () => ShipmentStatus.pending,
      )
          : null,
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.parse(map['timestamp']),
      imageUrl: map['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'status': status?.name,
      'location': location,
      'description': description,
      'timestamp': Timestamp.fromDate(timestamp),
      'imageUrl': imageUrl,
    };
  }
}