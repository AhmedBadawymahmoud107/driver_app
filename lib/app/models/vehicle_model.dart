import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

enum VehicleType {
  truck, // شاحنة
  van, // فان
  pickup, // بيك أب
  trailer, // مقطورة
  container, // حاوية
}

extension VehicleTypeExtension on VehicleType {
  String get displayName {
    switch (this) {
      case VehicleType.truck:
        return 'شاحنة';
      case VehicleType.van:
        return 'فان';
      case VehicleType.pickup:
        return 'بيك أب';
      case VehicleType.trailer:
        return 'مقطورة';
      case VehicleType.container:
        return 'حاوية';
    }
  }

  String get englishName {
    switch (this) {
      case VehicleType.truck:
        return 'truck';
      case VehicleType.van:
        return 'van';
      case VehicleType.pickup:
        return 'pickup';
      case VehicleType.trailer:
        return 'trailer';
      case VehicleType.container:
        return 'container';
    }
  }

  static VehicleType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'truck':
        return VehicleType.truck;
      case 'van':
        return VehicleType.van;
      case 'pickup':
        return VehicleType.pickup;
      case 'trailer':
        return VehicleType.trailer;
      case 'container':
        return VehicleType.container;
      default:
        return VehicleType.truck;
    }
  }
}

enum FuelType {
  diesel, // ديزل
  petrol, // بنزين
  electric, // كهربائي
  hybrid, // هجين
}

enum VehicleApprovalStatus {
  pending, // في الانتظار
  approved, // مقبول
  rejected, // مرفوض
}

extension VehicleApprovalStatusExtension on VehicleApprovalStatus {
  String get displayName {
    switch (this) {
      case VehicleApprovalStatus.pending:
        return 'في الانتظار';
      case VehicleApprovalStatus.approved:
        return 'مقبول';
      case VehicleApprovalStatus.rejected:
        return 'مرفوض';
    }
  }

  String get englishName {
    switch (this) {
      case VehicleApprovalStatus.pending:
        return 'pending';
      case VehicleApprovalStatus.approved:
        return 'approved';
      case VehicleApprovalStatus.rejected:
        return 'rejected';
    }
  }

  static VehicleApprovalStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return VehicleApprovalStatus.pending;
      case 'approved':
        return VehicleApprovalStatus.approved;
      case 'rejected':
        return VehicleApprovalStatus.rejected;
      default:
        return VehicleApprovalStatus.pending;
    }
  }
}

extension FuelTypeExtension on FuelType {
  String get displayName {
    switch (this) {
      case FuelType.diesel:
        return 'ديزل';
      case FuelType.petrol:
        return 'بنزين';
      case FuelType.electric:
        return 'كهربائي';
      case FuelType.hybrid:
        return 'هجين';
    }
  }

  String get englishName {
    switch (this) {
      case FuelType.diesel:
        return 'diesel';
      case FuelType.petrol:
        return 'petrol';
      case FuelType.electric:
        return 'electric';
      case FuelType.hybrid:
        return 'hybrid';
    }
  }

  static FuelType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'diesel':
        return FuelType.diesel;
      case 'petrol':
      case 'gasoline':
        return FuelType.petrol;
      case 'electric':
        return FuelType.electric;
      case 'hybrid':
        return FuelType.hybrid;
      default:
        return FuelType.diesel;
    }
  }
}

class VehicleModel {
  final String id;
  final String driverId;
  final String vehicleNumber;
  final VehicleType vehicleType;
  final String brand;
  final String model;
  final int year;
  final double loadCapacity; // in tons
  final FuelType fuelType;
  final String color;
  final DateTime? registrationExpiry;
  final DateTime? insuranceExpiry;
  final bool isActive;
  final VehicleApprovalStatus approvalStatus;
  final String? licenseFrontUrl; // Vehicle license (front) image URL
  final String? licenseBackUrl; // Vehicle license (back) image URL
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  VehicleModel({
    required this.id,
    required this.driverId,
    required this.vehicleNumber,
    required this.vehicleType,
    required this.brand,
    required this.model,
    required this.year,
    required this.loadCapacity,
    required this.fuelType,
    required this.color,
    this.registrationExpiry,
    this.insuranceExpiry,
    required this.isActive,
    this.approvalStatus = VehicleApprovalStatus.pending,
    this.licenseFrontUrl,
    this.licenseBackUrl,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Helper method to convert dynamic date field to DateTime
  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;

    // Handle Firestore Timestamp
    if (value is Timestamp) {
      return value.toDate();
    }

    // Handle DateTime object
    if (value is DateTime) {
      return value;
    }

    // Handle String
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        print('Error parsing date string: $e');
        return null;
      }
    }

    // Handle milliseconds since epoch (int)
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    print('Unknown date type: ${value.runtimeType}');
    return null;
  }

  /// Create VehicleModel from Map (Firestore data)
  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      id: map['id'] ?? '',
      driverId: map['driver_id'] ?? '',
      vehicleNumber: map['vehicle_number'] ?? '',
      vehicleType: VehicleTypeExtension.fromString(map['type'] ?? 'truck'),
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      year: map['year']?.toInt() ?? DateTime.now().year,
      loadCapacity: map['load_capacity']?.toDouble() ?? 0.0,
      fuelType: FuelTypeExtension.fromString(map['fuel_type'] ?? 'diesel'),
      color: map['color'] ?? '',
      registrationExpiry: _parseDateTime(map['registration_expiry']),
      insuranceExpiry: _parseDateTime(map['insurance_expiry']),
      isActive: map['is_active'] ?? true,
      approvalStatus: VehicleApprovalStatusExtension.fromString(
        map['approval_status'] ?? 'pending',
      ),
      licenseFrontUrl: map['license_front_url'],
      licenseBackUrl: map['license_back_url'],
      notes: map['notes'],
      createdAt: _parseDateTime(map['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(map['updated_at']) ?? DateTime.now(),
    );
  }

  /// Create VehicleModel from Firestore DocumentSnapshot
  factory VehicleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    // Use doc.id as the id
    data['id'] = doc.id;
    return VehicleModel.fromMap(data);
  }

  /// Create VehicleModel from JSON string
  factory VehicleModel.fromJson(String source) {
    return VehicleModel.fromMap(json.decode(source));
  }

  /// Convert VehicleModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'driver_id': driverId,
      'vehicle_number': vehicleNumber,
      'type': vehicleType.englishName,
      'brand': brand,
      'model': model,
      'year': year,
      'load_capacity': loadCapacity,
      'fuel_type': fuelType.englishName,
      'color': color,
      'registration_expiry': registrationExpiry?.toIso8601String(),
      'insurance_expiry': insuranceExpiry?.toIso8601String(),
      'is_active': isActive,
      'approval_status': approvalStatus.englishName,
      'license_front_url': licenseFrontUrl,
      'license_back_url': licenseBackUrl,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Convert VehicleModel to Map for Firestore with Timestamp objects
  Map<String, dynamic> toFirestore() {
    return {
      'driver_id': driverId,
      'vehicle_number': vehicleNumber,
      'type': vehicleType.englishName,
      'brand': brand,
      'model': model,
      'year': year,
      'load_capacity': loadCapacity,
      'fuel_type': fuelType.englishName,
      'color': color,
      'registration_expiry': registrationExpiry != null
          ? Timestamp.fromDate(registrationExpiry!)
          : null,
      'insurance_expiry': insuranceExpiry != null
          ? Timestamp.fromDate(insuranceExpiry!)
          : null,
      'is_active': isActive,
      'approval_status': approvalStatus.englishName,
      'license_front_url': licenseFrontUrl,
      'license_back_url': licenseBackUrl,
      'notes': notes,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at':
          FieldValue.serverTimestamp(), // Use server timestamp for updates
    };
  }

  /// Convert VehicleModel to JSON string
  String toJson() => json.encode(toMap());

  /// Create a copy of VehicleModel with updated fields
  VehicleModel copyWith({
    String? id,
    String? driverId,
    String? vehicleNumber,
    VehicleType? vehicleType,
    String? brand,
    String? model,
    int? year,
    double? loadCapacity,
    FuelType? fuelType,
    String? color,
    DateTime? registrationExpiry,
    DateTime? insuranceExpiry,
    bool? isActive,
    VehicleApprovalStatus? approvalStatus,
    String? licenseFrontUrl,
    String? licenseBackUrl,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      loadCapacity: loadCapacity ?? this.loadCapacity,
      fuelType: fuelType ?? this.fuelType,
      color: color ?? this.color,
      registrationExpiry: registrationExpiry ?? this.registrationExpiry,
      insuranceExpiry: insuranceExpiry ?? this.insuranceExpiry,
      isActive: isActive ?? this.isActive,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      licenseFrontUrl: licenseFrontUrl ?? this.licenseFrontUrl,
      licenseBackUrl: licenseBackUrl ?? this.licenseBackUrl,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Helper getters
  String get displayName => '$brand $model ($year)';
  String get typeDisplayName => vehicleType.displayName;
  String get fuelTypeDisplayName => fuelType.displayName;

  bool get isRegistrationExpired => registrationExpiry != null
      ? registrationExpiry!.isBefore(DateTime.now())
      : false;

  bool get isInsuranceExpired => insuranceExpiry != null
      ? insuranceExpiry!.isBefore(DateTime.now())
      : false;

  bool get isExpiringSoon {
    final now = DateTime.now();
    final in30Days = now.add(const Duration(days: 30));

    return (registrationExpiry != null &&
            registrationExpiry!.isBefore(in30Days)) ||
        (insuranceExpiry != null && insuranceExpiry!.isBefore(in30Days));
  }

  String get capacityText => '${loadCapacity.toStringAsFixed(1)} طن';

  String get statusText {
    if (approvalStatus == VehicleApprovalStatus.rejected) return 'مرفوض';
    if (approvalStatus == VehicleApprovalStatus.pending) return 'في الانتظار';
    if (approvalStatus == VehicleApprovalStatus.approved && !isActive)
      return 'غير نشط';
    if (approvalStatus == VehicleApprovalStatus.approved &&
        (isRegistrationExpired || isInsuranceExpired))
      return 'منتهي الصلاحية';
    if (approvalStatus == VehicleApprovalStatus.approved && isExpiringSoon)
      return 'ينتهي قريباً';
    if (approvalStatus == VehicleApprovalStatus.approved) return 'نشط';
    return approvalStatus.displayName;
  }

  @override
  String toString() {
    return 'VehicleModel(id: $id, vehicleNumber: $vehicleNumber, type: ${vehicleType.displayName})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VehicleModel &&
        other.id == id &&
        other.vehicleNumber == vehicleNumber;
  }

  @override
  int get hashCode => id.hashCode ^ vehicleNumber.hashCode;
}
