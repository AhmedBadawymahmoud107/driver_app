// lib/app/models/LoadModel.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:driver_app/app/models/vehicle_model.dart' show VehicleType;
import 'shipment_enums.dart';

class LoadModel {
  final String id;
  final String userId;
  final String title;
  final String pickupLocation;
  final String deliveryLocation;
  final LoadType loadType;
  final double weight;
  final VehicleType vehicleType;
  final double budget;
  final DateTime pickupDate;
  final DateTime? deliveryDate;
  final LoadStatus status;
  final String? description;
  final String? dimensions;
  final bool isUrgent;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int bidsCount;
  final int viewCount;
  final double? distance;
  final String? contactPerson;
  final String? contactPhone;
  final String? specialInstructions;
  final Map<String, double>? pickupCoordinates;
  final Map<String, double>? deliveryCoordinates;
  final List<String> images;
  final List<String> requirements;

  // Shipment specific fields
  final String? assignedDriverId;
  final String? driverName;
  final String? driverPhone;
  final String? driverPhotoUrl;
  final String? vehicleNumber;
  final double? acceptedBidAmount;
  final PaymentStatus paymentStatus;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final List<TrackingUpdate> trackingUpdates;
  final List<String> documents;
  final String? notes;
  final double? driverRating;

  LoadModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.pickupLocation,
    required this.deliveryLocation,
    required this.loadType,
    required this.weight,
    required this.vehicleType,
    required this.budget,
    required this.pickupDate,
    this.deliveryDate,
    this.status = LoadStatus.posted,
    this.description,
    this.dimensions,
    this.isUrgent = false,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.bidsCount = 0,
    this.viewCount = 0,
    this.distance,
    this.contactPerson,
    this.contactPhone,
    this.specialInstructions,
    this.pickupCoordinates,
    this.deliveryCoordinates,
    this.images = const [],
    this.requirements = const [],
    this.assignedDriverId,
    this.driverName,
    this.driverPhone,
    this.driverPhotoUrl,
    this.vehicleNumber,
    this.acceptedBidAmount,
    this.paymentStatus = PaymentStatus.pending,
    this.startedAt,
    this.completedAt,
    this.trackingUpdates = const [],
    this.documents = const [],
    this.notes,
    this.driverRating,
  });

  factory LoadModel.fromMap(Map<String, dynamic> map) {
    return LoadModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      pickupLocation: map['pickupLocation'] ?? '',
      deliveryLocation: map['deliveryLocation'] ?? '',
      loadType: _parseLoadType(map['loadType']),
      weight: (map['weight'] ?? 0.0).toDouble(),
      vehicleType: _parseVehicleType(map['vehicleType']),
      budget: (map['budget'] ?? 0.0).toDouble(),
      pickupDate: map['pickupDate'] is Timestamp
          ? (map['pickupDate'] as Timestamp).toDate()
          : DateTime.parse(map['pickupDate']),
      deliveryDate: map['deliveryDate'] != null
          ? (map['deliveryDate'] is Timestamp
          ? (map['deliveryDate'] as Timestamp).toDate()
          : DateTime.parse(map['deliveryDate']))
          : null,
      status: _parseLoadStatus(map['status']),
      description: map['description'],
      dimensions: map['dimensions'],
      isUrgent: map['isUrgent'] ?? false,
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.parse(map['updatedAt']))
          : null,
      bidsCount: map['bidsCount'] ?? 0,
      viewCount: map['viewCount'] ?? 0,
      distance: map['distance']?.toDouble(),
      contactPerson: map['contactPerson'],
      contactPhone: map['contactPhone'],
      specialInstructions: map['specialInstructions'],
      pickupCoordinates: map['pickupCoordinates'] != null
          ? Map<String, double>.from(map['pickupCoordinates'].map(
              (key, value) => MapEntry(key, (value ?? 0.0).toDouble())))
          : null,
      deliveryCoordinates: map['deliveryCoordinates'] != null
          ? Map<String, double>.from(map['deliveryCoordinates'].map(
              (key, value) => MapEntry(key, (value ?? 0.0).toDouble())))
          : null,
      images: map['images'] != null ? List<String>.from(map['images']) : [],
      requirements: map['requirements'] != null
          ? List<String>.from(map['requirements'])
          : [],
      assignedDriverId: map['assignedDriverId'],
      driverName: map['driverName'],
      driverPhone: map['driverPhone'],
      driverPhotoUrl: map['driverPhotoUrl'],
      vehicleNumber: map['vehicleNumber'],
      acceptedBidAmount: map['acceptedBidAmount']?.toDouble(),
      paymentStatus: map['paymentStatus'] != null
          ? PaymentStatus.values.firstWhere(
            (e) => e.name == map['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      )
          : PaymentStatus.pending,
      startedAt: map['startedAt'] != null
          ? (map['startedAt'] is Timestamp
          ? (map['startedAt'] as Timestamp).toDate()
          : DateTime.parse(map['startedAt']))
          : null,
      completedAt: map['completedAt'] != null
          ? (map['completedAt'] is Timestamp
          ? (map['completedAt'] as Timestamp).toDate()
          : DateTime.parse(map['completedAt']))
          : null,
      trackingUpdates: map['trackingUpdates'] != null
          ? (map['trackingUpdates'] as List)
          .map((e) => TrackingUpdate.fromMap(e))
          .toList()
          : [],
      documents: map['documents'] != null
          ? List<String>.from(map['documents'])
          : [],
      notes: map['notes'],
      driverRating: map['driverRating']?.toDouble(),
    );
  }

  static LoadType _parseLoadType(dynamic value) {
    if (value == null) return LoadType.general;
    String enumStr = value.toString();
    if (enumStr.startsWith('LoadType.')) {
      enumStr = enumStr.substring(9);
    }
    return LoadType.values.firstWhere(
          (e) => e.name == enumStr,
      orElse: () => LoadType.general,
    );
  }

  static VehicleType _parseVehicleType(dynamic value) {
    if (value == null) return VehicleType.truck;
    String enumStr = value.toString();
    if (enumStr.startsWith('VehicleType.')) {
      enumStr = enumStr.substring(12);
    }
    return VehicleType.values.firstWhere(
          (e) => e.name == enumStr,
      orElse: () => VehicleType.truck,
    );
  }

  static LoadStatus _parseLoadStatus(dynamic value) {
    if (value == null) return LoadStatus.posted;
    String enumStr = value.toString();
    if (enumStr.startsWith('LoadStatus.')) {
      enumStr = enumStr.substring(11);
    }
    return LoadStatus.values.firstWhere(
          (e) => e.name == enumStr,
      orElse: () => LoadStatus.posted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'pickupLocation': pickupLocation,
      'deliveryLocation': deliveryLocation,
      'loadType': loadType.name,
      'weight': weight,
      'vehicleType': vehicleType.name,
      'budget': budget,
      'pickupDate': Timestamp.fromDate(pickupDate),
      'deliveryDate': deliveryDate != null ? Timestamp.fromDate(deliveryDate!) : null,
      'status': status.name,
      'description': description,
      'dimensions': dimensions,
      'isUrgent': isUrgent,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'bidsCount': bidsCount,
      'viewCount': viewCount,
      'distance': distance,
      'contactPerson': contactPerson,
      'contactPhone': contactPhone,
      'specialInstructions': specialInstructions,
      'pickupCoordinates': pickupCoordinates,
      'deliveryCoordinates': deliveryCoordinates,
      'images': images,
      'requirements': requirements,
      'assignedDriverId': assignedDriverId,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'driverPhotoUrl': driverPhotoUrl,
      'vehicleNumber': vehicleNumber,
      'acceptedBidAmount': acceptedBidAmount,
      'paymentStatus': paymentStatus.name,
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'trackingUpdates': trackingUpdates.map((e) => e.toMap()).toList(),
      'documents': documents,
      'notes': notes,
      'driverRating': driverRating,
    };
  }

  LoadModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? pickupLocation,
    String? deliveryLocation,
    LoadType? loadType,
    double? weight,
    VehicleType? vehicleType,
    double? budget,
    DateTime? pickupDate,
    DateTime? deliveryDate,
    LoadStatus? status,
    String? description,
    String? dimensions,
    bool? isUrgent,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? bidsCount,
    int? viewCount,
    double? distance,
    String? contactPerson,
    String? contactPhone,
    String? specialInstructions,
    Map<String, double>? pickupCoordinates,
    Map<String, double>? deliveryCoordinates,
    List<String>? images,
    List<String>? requirements,
    String? assignedDriverId,
    String? driverName,
    String? driverPhone,
    String? driverPhotoUrl,
    String? vehicleNumber,
    double? acceptedBidAmount,
    PaymentStatus? paymentStatus,
    DateTime? startedAt,
    DateTime? completedAt,
    List<TrackingUpdate>? trackingUpdates,
    List<String>? documents,
    String? notes,
    double? driverRating,
  }) {
    return LoadModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      deliveryLocation: deliveryLocation ?? this.deliveryLocation,
      loadType: loadType ?? this.loadType,
      weight: weight ?? this.weight,
      vehicleType: vehicleType ?? this.vehicleType,
      budget: budget ?? this.budget,
      pickupDate: pickupDate ?? this.pickupDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      status: status ?? this.status,
      description: description ?? this.description,
      dimensions: dimensions ?? this.dimensions,
      isUrgent: isUrgent ?? this.isUrgent,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      bidsCount: bidsCount ?? this.bidsCount,
      viewCount: viewCount ?? this.viewCount,
      distance: distance ?? this.distance,
      contactPerson: contactPerson ?? this.contactPerson,
      contactPhone: contactPhone ?? this.contactPhone,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      pickupCoordinates: pickupCoordinates ?? this.pickupCoordinates,
      deliveryCoordinates: deliveryCoordinates ?? this.deliveryCoordinates,
      images: images ?? this.images,
      requirements: requirements ?? this.requirements,
      assignedDriverId: assignedDriverId ?? this.assignedDriverId,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      driverPhotoUrl: driverPhotoUrl ?? this.driverPhotoUrl,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      acceptedBidAmount: acceptedBidAmount ?? this.acceptedBidAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      trackingUpdates: trackingUpdates ?? this.trackingUpdates,
      documents: documents ?? this.documents,
      notes: notes ?? this.notes,
      driverRating: driverRating ?? this.driverRating,
    );
  }

  String get formattedBudget => '${budget.toStringAsFixed(0)} دينار';
  String get formattedWeight => '${weight.toStringAsFixed(0)} kg';
  String get formattedAmount => '${(acceptedBidAmount ?? budget).toStringAsFixed(0)} دينار';
  bool get isAssigned => assignedDriverId != null && assignedDriverId!.isNotEmpty;
  bool get isActiveLoad => isActive && (status == LoadStatus.posted || status == LoadStatus.bidding);
  bool get hasCoordinates => pickupCoordinates != null;
  bool get hasImages => images.isNotEmpty;
  bool get hasRequirements => requirements.isNotEmpty;
  bool get hasContact => contactPerson != null && contactPhone != null;

  String get formattedDistance {
    if (distance == null) return 'Distance not available';
    if (distance! < 1) {
      return '${(distance! * 1000).toStringAsFixed(0)} m';
    }
    return '${distance!.toStringAsFixed(1)} km';
  }

  @override
  String toString() => 'LoadModel(id: $id, title: $title, status: $status)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoadModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class BidModel {
  final String id;
  final String loadId;
  final String driverId;
  final String driverName;
  final double bidAmount;
  final String vehicleType;
  final String vehicleNumber;
  final DateTime estimatedPickup;
  final DateTime estimatedDelivery;
  final BidStatus status;
  final String? notes;
  final DateTime createdAt;
  final double driverRating;
  final int completedTrips;

  BidModel({
    required this.id,
    required this.loadId,
    required this.driverId,
    required this.driverName,
    required this.bidAmount,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.estimatedPickup,
    required this.estimatedDelivery,
    this.status = BidStatus.pending,
    this.notes,
    required this.createdAt,
    this.driverRating = 0.0,
    this.completedTrips = 0,
  });

  factory BidModel.fromMap(Map<String, dynamic> map) {
    return BidModel(
      id: map['id'] ?? '',
      loadId: map['loadId'] ?? '',
      driverId: map['driverId'] ?? '',
      driverName: map['driverName'] ?? '',
      bidAmount: (map['bidAmount'] ?? 0.0).toDouble(),
      vehicleType: map['vehicleType'] ?? '',
      vehicleNumber: map['vehicleNumber'] ?? '',
      estimatedPickup: map['estimatedPickup'] is Timestamp
          ? (map['estimatedPickup'] as Timestamp).toDate()
          : DateTime.parse(map['estimatedPickup']),
      estimatedDelivery: map['estimatedDelivery'] is Timestamp
          ? (map['estimatedDelivery'] as Timestamp).toDate()
          : DateTime.parse(map['estimatedDelivery']),
      status: BidStatus.values.firstWhere(
            (e) => e.name == map['status'],
        orElse: () => BidStatus.pending,
      ),
      notes: map['notes'],
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.parse(map['createdAt']),
      driverRating: (map['driverRating'] ?? 0.0).toDouble(),
      completedTrips: map['completedTrips'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loadId': loadId,
      'driverId': driverId,
      'driverName': driverName,
      'bidAmount': bidAmount,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'estimatedPickup': Timestamp.fromDate(estimatedPickup),
      'estimatedDelivery': Timestamp.fromDate(estimatedDelivery),
      'status': status.name,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'driverRating': driverRating,
      'completedTrips': completedTrips,
    };
  }

  String get formattedBidAmount => '${bidAmount.toStringAsFixed(0)} دينار';
  String get formattedRating => driverRating.toStringAsFixed(1);

  BidModel copyWith({
    String? id,
    String? loadId,
    String? driverId,
    String? driverName,
    double? bidAmount,
    String? vehicleType,
    String? vehicleNumber,
    DateTime? estimatedPickup,
    DateTime? estimatedDelivery,
    BidStatus? status,
    String? notes,
    DateTime? createdAt,
    double? driverRating,
    int? completedTrips,
  }) {
    return BidModel(
      id: id ?? this.id,
      loadId: loadId ?? this.loadId,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      bidAmount: bidAmount ?? this.bidAmount,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      estimatedPickup: estimatedPickup ?? this.estimatedPickup,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      driverRating: driverRating ?? this.driverRating,
      completedTrips: completedTrips ?? this.completedTrips,
    );
  }
}

enum LoadType {
  general,
  fragile,
  electronics,
  food,
  furniture,
  construction,
  automotive,
  textiles,
  pharmaceuticals,
  hazardous,
}

enum LoadStatus {
  posted,
  bidding,
  assigned,
  pickup,
  inProgress,
  completed,
  cancelled,
  expired,
}

enum BidStatus {
  pending,
  accepted,
  rejected,
  cancelled,
  expired,
}

extension LoadTypeExtension on LoadType {
  String get displayName {
    switch (this) {
      case LoadType.general: return 'General Cargo';
      case LoadType.fragile: return 'Fragile Items';
      case LoadType.electronics: return 'Electronics';
      case LoadType.food: return 'Food & Beverages';
      case LoadType.furniture: return 'Furniture';
      case LoadType.construction: return 'Construction Materials';
      case LoadType.automotive: return 'Automotive Parts';
      case LoadType.textiles: return 'Textiles';
      case LoadType.pharmaceuticals: return 'Pharmaceuticals';
      case LoadType.hazardous: return 'Hazardous Materials';
    }
  }

  String get icon {
    switch (this) {
      case LoadType.general: return '📦';
      case LoadType.fragile: return '🔸';
      case LoadType.electronics: return '📱';
      case LoadType.food: return '🍎';
      case LoadType.furniture: return '🪑';
      case LoadType.construction: return '🏗️';
      case LoadType.automotive: return '🔧';
      case LoadType.textiles: return '🧵';
      case LoadType.pharmaceuticals: return '💊';
      case LoadType.hazardous: return '⚠️';
    }
  }
}

extension LoadStatusExtension on LoadStatus {
  String get displayName {
    switch (this) {
      case LoadStatus.posted: return 'Posted';
      case LoadStatus.bidding: return 'Accepting Bids';
      case LoadStatus.assigned: return 'Assigned';
      case LoadStatus.pickup: return 'Pickup';
      case LoadStatus.inProgress: return 'In Progress';
      case LoadStatus.completed: return 'Completed';
      case LoadStatus.cancelled: return 'Cancelled';
      case LoadStatus.expired: return 'Expired';
    }
  }
}

extension BidStatusExtension on BidStatus {
  String get displayName {
    switch (this) {
      case BidStatus.pending: return 'Pending';
      case BidStatus.accepted: return 'Accepted';
      case BidStatus.rejected: return 'Rejected';
      case BidStatus.cancelled: return 'Cancelled';
      case BidStatus.expired: return 'Expired';
    }
  }
}

class TrackingUpdate {
  final String id;
  final LoadStatus? status;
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
          ? LoadStatus.values.firstWhere(
            (e) => e.name == map['status'],
        orElse: () => LoadStatus.posted,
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