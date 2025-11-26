import 'package:cloud_firestore/cloud_firestore.dart';

class DriverModel {
  final String firebaseUid;
  final String name;
  final String email;
  final String phone;
  final String? address;
  final String availabilityStatus;
  final double cancellationRate;
  final int cancelledRides;
  final String city;
  final int completedRides;
  final double completionRate;
  final String country;
  final String createdAt;
  final String dateOfBirth;
  final String gender;
  final String issuingState;
  final String joinDate;
  final String? lastActive;
  final String lastModifiedBy;
  final double? latitude;
  final String licenseClass;
  final String licenseExpiry;
  final String licenseNumber;
  final String licenseType;
  final String locationAddress;
  final double? longitude;
  final String postalCode;
  final String rating;
  final String state;
  final String status;
  final String syncUpdatedAt;
  final String totalEarnings;
  final int totalRides;
  final String updatedAt;
  final String verificationStatus;
  final String? verifiedAt;

  // Enhanced fields for vehicle management
  final List<String> vehicleIds;
  final int totalVehicles;
  final String? lastVehicleAdded;
  final String? lastVehicleAddedAt;
  final String? vehicleCountUpdatedAt;
  final String? vehicleSyncAt;

  DriverModel({
    required this.firebaseUid,
    required this.name,
    required this.email,
    required this.phone,
    this.address,
    this.availabilityStatus = 'offline',
    this.cancellationRate = 0.0,
    this.cancelledRides = 0,
    required this.city,
    this.completedRides = 0,
    this.completionRate = 0.0,
    required this.country,
    required this.createdAt,
    required this.dateOfBirth,
    required this.gender,
    required this.issuingState,
    required this.joinDate,
    this.lastActive,
    this.lastModifiedBy = 'system',
    this.latitude,
    this.licenseClass = '',
    required this.licenseExpiry,
    required this.licenseNumber,
    this.licenseType = '',
    this.locationAddress = '',
    this.longitude,
    required this.postalCode,
    this.rating = '5.00',
    required this.state,
    this.status = 'active',
    required this.syncUpdatedAt,
    this.totalEarnings = '0.00',
    this.totalRides = 0,
    required this.updatedAt,
    this.verificationStatus = 'pending',
    this.verifiedAt,
    // Enhanced vehicle fields
    this.vehicleIds = const [],
    this.totalVehicles = 0,
    this.lastVehicleAdded,
    this.lastVehicleAddedAt,
    this.vehicleCountUpdatedAt,
    this.vehicleSyncAt,
  });

  factory DriverModel.fromMap(Map<String, dynamic> map) {
    return DriverModel(
      firebaseUid: map['firebase_uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'],
      availabilityStatus: map['availability_status'] ?? 'offline',
      cancellationRate: (map['cancellation_rate'] ?? 0).toDouble(),
      cancelledRides: map['cancelled_rides'] ?? 0,
      city: map['city'] ?? '',
      completedRides: map['completed_rides'] ?? 0,
      completionRate: (map['completion_rate'] ?? 0).toDouble(),
      country: map['country'] ?? '',
      createdAt: map['created_at'] ?? '',
      dateOfBirth: map['date_of_birth'] ?? '',
      gender: map['gender'] ?? '',
      issuingState: map['issuing_state'] ?? '',
      joinDate: map['join_date'] ?? '',
      lastActive: map['last_active'],
      lastModifiedBy: map['last_modified_by'] ?? 'system',
      latitude: map['latitude']?.toDouble(),
      licenseClass: map['license_class'] ?? '',
      licenseExpiry: map['license_expiry'] ?? '',
      licenseNumber: map['license_number'] ?? '',
      licenseType: map['license_type'] ?? '',
      locationAddress: map['location_address'] ?? '',
      longitude: map['longitude']?.toDouble(),
      postalCode: map['postal_code'] ?? '',
      rating: map['rating'] ?? '5.00',
      state: map['state'] ?? '',
      status: map['status'] ?? 'active',
      syncUpdatedAt: map['sync_updated_at'] ?? '',
      totalEarnings: map['total_earnings'] ?? '0.00',
      totalRides: map['total_rides'] ?? 0,
      updatedAt: map['updated_at'] ?? '',
      verificationStatus: map['verification_status'] ?? 'pending',
      verifiedAt: map['verified_at'],
      // Enhanced vehicle fields
      vehicleIds: map['vehicle_ids'] != null
          ? List<String>.from(map['vehicle_ids'])
          : [],
      totalVehicles: map['total_vehicles'] ?? 0,
      lastVehicleAdded: map['last_vehicle_added'],
      lastVehicleAddedAt: map['last_vehicle_added_at'],
      vehicleCountUpdatedAt: map['vehicle_count_updated_at'],
      vehicleSyncAt: map['vehicle_sync_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firebase_uid': firebaseUid,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'availability_status': availabilityStatus,
      'cancellation_rate': cancellationRate,
      'cancelled_rides': cancelledRides,
      'city': city,
      'completed_rides': completedRides,
      'completion_rate': completionRate,
      'country': country,
      'created_at': createdAt,
      'date_of_birth': dateOfBirth,
      'gender': gender,
      'issuing_state': issuingState,
      'join_date': joinDate,
      'last_active': lastActive,
      'last_modified_by': lastModifiedBy,
      'latitude': latitude,
      'license_class': licenseClass,
      'license_expiry': licenseExpiry,
      'license_number': licenseNumber,
      'license_type': licenseType,
      'location_address': locationAddress,
      'longitude': longitude,
      'postal_code': postalCode,
      'rating': rating,
      'state': state,
      'status': status,
      'sync_updated_at': syncUpdatedAt,
      'total_earnings': totalEarnings,
      'total_rides': totalRides,
      'updated_at': updatedAt,
      'verification_status': verificationStatus,
      'verified_at': verifiedAt,
      // Enhanced vehicle fields
      'vehicle_ids': vehicleIds,
      'total_vehicles': totalVehicles,
      'last_vehicle_added': lastVehicleAdded,
      'last_vehicle_added_at': lastVehicleAddedAt,
      'vehicle_count_updated_at': vehicleCountUpdatedAt,
      'vehicle_sync_at': vehicleSyncAt,
    };
  }

  DriverModel copyWith({
    String? firebaseUid,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? availabilityStatus,
    double? cancellationRate,
    int? cancelledRides,
    String? city,
    int? completedRides,
    double? completionRate,
    String? country,
    String? createdAt,
    String? dateOfBirth,
    String? gender,
    String? issuingState,
    String? joinDate,
    String? lastActive,
    String? lastModifiedBy,
    double? latitude,
    String? licenseClass,
    String? licenseExpiry,
    String? licenseNumber,
    String? licenseType,
    String? locationAddress,
    double? longitude,
    String? postalCode,
    String? rating,
    String? state,
    String? status,
    String? syncUpdatedAt,
    String? totalEarnings,
    int? totalRides,
    String? updatedAt,
    String? verificationStatus,
    String? verifiedAt,
    // Enhanced vehicle fields
    List<String>? vehicleIds,
    int? totalVehicles,
    String? lastVehicleAdded,
    String? lastVehicleAddedAt,
    String? vehicleCountUpdatedAt,
    String? vehicleSyncAt,
  }) {
    return DriverModel(
      firebaseUid: firebaseUid ?? this.firebaseUid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      availabilityStatus: availabilityStatus ?? this.availabilityStatus,
      cancellationRate: cancellationRate ?? this.cancellationRate,
      cancelledRides: cancelledRides ?? this.cancelledRides,
      city: city ?? this.city,
      completedRides: completedRides ?? this.completedRides,
      completionRate: completionRate ?? this.completionRate,
      country: country ?? this.country,
      createdAt: createdAt ?? this.createdAt,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      issuingState: issuingState ?? this.issuingState,
      joinDate: joinDate ?? this.joinDate,
      lastActive: lastActive ?? this.lastActive,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
      latitude: latitude ?? this.latitude,
      licenseClass: licenseClass ?? this.licenseClass,
      licenseExpiry: licenseExpiry ?? this.licenseExpiry,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseType: licenseType ?? this.licenseType,
      locationAddress: locationAddress ?? this.locationAddress,
      longitude: longitude ?? this.longitude,
      postalCode: postalCode ?? this.postalCode,
      rating: rating ?? this.rating,
      state: state ?? this.state,
      status: status ?? this.status,
      syncUpdatedAt: syncUpdatedAt ?? this.syncUpdatedAt,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      totalRides: totalRides ?? this.totalRides,
      updatedAt: updatedAt ?? this.updatedAt,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      // Enhanced vehicle fields
      vehicleIds: vehicleIds ?? this.vehicleIds,
      totalVehicles: totalVehicles ?? this.totalVehicles,
      lastVehicleAdded: lastVehicleAdded ?? this.lastVehicleAdded,
      lastVehicleAddedAt: lastVehicleAddedAt ?? this.lastVehicleAddedAt,
      vehicleCountUpdatedAt: vehicleCountUpdatedAt ?? this.vehicleCountUpdatedAt,
      vehicleSyncAt: vehicleSyncAt ?? this.vehicleSyncAt,
    );
  }

  // Helper methods based on your database structure
  bool get isActive => status == 'active';
  bool get isVerified => verificationStatus == 'verified';
  bool get isPending => verificationStatus == 'pending';
  bool get isAvailable => availabilityStatus == 'available';
  bool get isOffline => availabilityStatus == 'offline';

  String get displayName => name.isNotEmpty ? name : email.split('@').first;
  String get formattedRating => double.tryParse(rating)?.toStringAsFixed(1) ?? '0.0';
  String get formattedEarnings => '$totalEarnings دينار';

  bool get hasCompletedRides => completedRides > 0;
  bool get hasLocation => latitude != null && longitude != null;
  bool get hasAddress => address != null && address!.isNotEmpty;

  // Enhanced vehicle helper methods
  bool get hasVehicles => vehicleIds.isNotEmpty;
  int get vehicleCount => vehicleIds.length;
  bool get hasMultipleVehicles => vehicleIds.length > 1;

  String get vehicleStatusText {
    if (vehicleIds.isEmpty) return 'لا توجد مركبات';
    if (vehicleIds.length == 1) return 'مركبة واحدة';
    return '${vehicleIds.length} مركبات';
  }

  bool get hasRecentVehicleActivity => lastVehicleAddedAt != null;

  DateTime? get lastVehicleAddedDate {
    if (lastVehicleAddedAt == null) return null;
    try {
      return DateTime.parse(lastVehicleAddedAt!);
    } catch (e) {
      return null;
    }
  }

  String get verificationStatusArabic {
    switch (verificationStatus) {
      case 'verified':
        return 'موثق';
      case 'pending':
        return 'قيد المراجعة';
      case 'rejected':
        return 'مرفوض';
      default:
        return 'غير محدد';
    }
  }

  String get availabilityStatusArabic {
    switch (availabilityStatus) {
      case 'available':
        return 'متاح';
      case 'busy':
        return 'مشغول';
      case 'offline':
        return 'غير متصل';
      case 'on_trip':
        return 'في رحلة';
      default:
        return 'غير محدد';
    }
  }

  String get genderArabic {
    switch (gender) {
      case 'male':
        return 'ذكر';
      case 'female':
        return 'أنثى';
      default:
        return 'غير محدد';
    }
  }

  bool get isLicenseExpired {
    try {
      final expiryDate = DateTime.parse(licenseExpiry);
      return expiryDate.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  bool get isLicenseExpiringSoon {
    try {
      final expiryDate = DateTime.parse(licenseExpiry);
      return expiryDate.isBefore(DateTime.now().add(const Duration(days: 30)));
    } catch (e) {
      return false;
    }
  }

  int? get daysUntilLicenseExpiry {
    try {
      final expiryDate = DateTime.parse(licenseExpiry);
      return expiryDate.difference(DateTime.now()).inDays;
    } catch (e) {
      return null;
    }
  }

  @override
  String toString() => 'DriverModel(firebaseUid: $firebaseUid, name: $name, status: $status, vehicles: ${vehicleIds.length})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DriverModel && other.firebaseUid == firebaseUid;
  }

  @override
  int get hashCode => firebaseUid.hashCode;
}

// Enum for availability status based on your database values
enum DriverAvailabilityStatus {
  available,
  busy,
  offline,
  onTrip,
  emergency
}

extension DriverAvailabilityStatusExtension on DriverAvailabilityStatus {
  String get value {
    switch (this) {
      case DriverAvailabilityStatus.available:
        return 'available';
      case DriverAvailabilityStatus.busy:
        return 'busy';
      case DriverAvailabilityStatus.offline:
        return 'offline';
      case DriverAvailabilityStatus.onTrip:
        return 'on_trip';
      case DriverAvailabilityStatus.emergency:
        return 'emergency';
    }
  }

  String get displayNameArabic {
    switch (this) {
      case DriverAvailabilityStatus.available:
        return 'متاح';
      case DriverAvailabilityStatus.busy:
        return 'مشغول';
      case DriverAvailabilityStatus.offline:
        return 'غير متصل';
      case DriverAvailabilityStatus.onTrip:
        return 'في رحلة';
      case DriverAvailabilityStatus.emergency:
        return 'طوارئ';
    }
  }
}

// Enum for verification status
enum DriverVerificationStatus {
  pending,
  verified,
  rejected,
}

extension DriverVerificationStatusExtension on DriverVerificationStatus {
  String get value {
    switch (this) {
      case DriverVerificationStatus.pending:
        return 'pending';
      case DriverVerificationStatus.verified:
        return 'verified';
      case DriverVerificationStatus.rejected:
        return 'rejected';
    }
  }

  String get displayNameArabic {
    switch (this) {
      case DriverVerificationStatus.pending:
        return 'قيد المراجعة';
      case DriverVerificationStatus.verified:
        return 'موثق';
      case DriverVerificationStatus.rejected:
        return 'مرفوض';
    }
  }
}