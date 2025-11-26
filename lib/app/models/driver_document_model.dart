import 'package:cloud_firestore/cloud_firestore.dart';

class DriverDocumentModel {
  final String id;
  final String driverFirebaseUid;
  final String? vehicleId;
  final DocumentType documentType;
  final String documentName;
  final String? filePath;
  final String? fileName;
  final int? fileSize;
  final String? mimeType;
  final String? originalName;
  final UploadStatus uploadStatus;
  final VerificationStatus verificationStatus;
  final DateTime? verificationDate;
  final String? verifiedBy;
  final String? verificationNotes;
  final DateTime? expiryDate;
  final bool isRequired;
  final String? uploadedBy;
  final String? downloadUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool firebaseSynced;
  final DateTime? firebaseSyncedAt;

  DriverDocumentModel({
    required this.id,
    required this.driverFirebaseUid,
    this.vehicleId,
    required this.documentType,
    this.documentName = '',
    this.filePath,
    this.fileName,
    this.fileSize,
    this.mimeType,
    this.originalName,
    this.uploadStatus = UploadStatus.pending,
    this.verificationStatus = VerificationStatus.pending,
    this.verificationDate,
    this.verifiedBy,
    this.verificationNotes,
    this.expiryDate,
    this.isRequired = false,
    this.uploadedBy,
    this.downloadUrl,
    required this.createdAt,
    this.updatedAt,
    this.firebaseSynced = false,
    this.firebaseSyncedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driver_firebase_uid': driverFirebaseUid,
      'vehicle_id': vehicleId,
      'document_type': documentType.name,
      'document_name': documentName,
      'file_path': filePath,
      'file_name': fileName,
      'file_size': fileSize,
      'mime_type': mimeType,
      'original_name': originalName,
      'upload_status': uploadStatus.name,
      'verification_status': verificationStatus.name,
      'verification_date': verificationDate != null
          ? Timestamp.fromDate(verificationDate!)
          : null,
      'verified_by': verifiedBy,
      'verification_notes': verificationNotes,
      'expiry_date': expiryDate != null
          ? Timestamp.fromDate(expiryDate!)
          : null,
      'is_required': isRequired,
      'uploaded_by': uploadedBy,
      'download_url': downloadUrl,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'firebase_synced': firebaseSynced,
      'firebase_synced_at': firebaseSyncedAt != null
          ? Timestamp.fromDate(firebaseSyncedAt!)
          : null,
    };
  }

  factory DriverDocumentModel.fromMap(Map<String, dynamic> map) {
    return DriverDocumentModel(
      id: map['id'] ?? '',
      driverFirebaseUid: map['driver_firebase_uid'] ?? '',
      vehicleId: map['vehicle_id'],
      documentType: DocumentType.values.firstWhere(
        (e) => e.name == map['document_type'],
        orElse: () => DocumentType.other,
      ),
      documentName: map['document_name'] ?? '',
      filePath: map['file_path'],
      fileName: map['file_name'],
      fileSize: map['file_size'],
      mimeType: map['mime_type'],
      originalName: map['original_name'],
      uploadStatus: UploadStatus.values.firstWhere(
        (e) => e.name == map['upload_status'],
        orElse: () => UploadStatus.pending,
      ),
      verificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.name == map['verification_status'],
        orElse: () => VerificationStatus.pending,
      ),
      verificationDate: map['verification_date'] != null
          ? (map['verification_date'] as Timestamp).toDate()
          : null,
      verifiedBy: map['verified_by'],
      verificationNotes: map['verification_notes'],
      expiryDate: map['expiry_date'] != null
          ? (map['expiry_date'] as Timestamp).toDate()
          : null,
      isRequired: map['is_required'] ?? false,
      uploadedBy: map['uploaded_by'],
      downloadUrl: map['download_url'],
      createdAt: map['created_at'] != null
          ? (map['created_at'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? (map['updated_at'] as Timestamp).toDate()
          : null,
      firebaseSynced: map['firebase_synced'] ?? false,
      firebaseSyncedAt: map['firebase_synced_at'] != null
          ? (map['firebase_synced_at'] as Timestamp).toDate()
          : null,
    );
  }

  DriverDocumentModel copyWith({
    String? id,
    String? driverFirebaseUid,
    String? vehicleId,
    DocumentType? documentType,
    String? documentName,
    String? filePath,
    String? fileName,
    int? fileSize,
    String? mimeType,
    String? originalName,
    UploadStatus? uploadStatus,
    VerificationStatus? verificationStatus,
    DateTime? verificationDate,
    String? verifiedBy,
    String? verificationNotes,
    DateTime? expiryDate,
    bool? isRequired,
    String? uploadedBy,
    String? downloadUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? firebaseSynced,
    DateTime? firebaseSyncedAt,
  }) {
    return DriverDocumentModel(
      id: id ?? this.id,
      driverFirebaseUid: driverFirebaseUid ?? this.driverFirebaseUid,
      vehicleId: vehicleId ?? this.vehicleId,
      documentType: documentType ?? this.documentType,
      documentName: documentName ?? this.documentName,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      mimeType: mimeType ?? this.mimeType,
      originalName: originalName ?? this.originalName,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationDate: verificationDate ?? this.verificationDate,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      verificationNotes: verificationNotes ?? this.verificationNotes,
      expiryDate: expiryDate ?? this.expiryDate,
      isRequired: isRequired ?? this.isRequired,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      firebaseSynced: firebaseSynced ?? this.firebaseSynced,
      firebaseSyncedAt: firebaseSyncedAt ?? this.firebaseSyncedAt,
    );
  }

  // Helper methods
  bool get isVerified => verificationStatus == VerificationStatus.verified;
  bool get isPending => verificationStatus == VerificationStatus.pending;
  bool get isRejected => verificationStatus == VerificationStatus.rejected;
  bool get isUploaded => uploadStatus == UploadStatus.success;

  bool get isExpired {
    if (expiryDate == null) return false;
    return expiryDate!.isBefore(DateTime.now());
  }

  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    return expiryDate!.isBefore(DateTime.now().add(const Duration(days: 30)));
  }

  bool get isDriverDocument => vehicleId == null;
  bool get isVehicleDocument => vehicleId != null;

  String get fileSizeFormatted {
    if (fileSize == null) return '0 B';

    const units = ['B', 'KB', 'MB', 'GB'];
    double size = fileSize!.toDouble();
    int unit = 0;

    while (size >= 1024 && unit < units.length - 1) {
      size /= 1024;
      unit++;
    }

    return '${size.toStringAsFixed(2)} ${units[unit]}';
  }

  bool get isImage {
    if (mimeType == null) return false;
    return [
      'image/jpeg',
      'image/jpg',
      'image/png',
      'image/gif',
      'image/webp',
    ].contains(mimeType!.toLowerCase());
  }

  bool get isPdf => mimeType?.toLowerCase() == 'application/pdf';

  int? get daysUntilExpiry {
    if (expiryDate == null) return null;
    return expiryDate!.difference(DateTime.now()).inDays;
  }
}

enum DocumentType {
  profilePhoto,
  driversLicense,
  vehicleRegistration,
  vehiclePhoto,
  insuranceCertificate,
  inspectionCertificate,
  backgroundCheck,
  bankStatement,
  taxDocument,
  medicalCertificate,
  pucCertificate,
  fitnessCard,
  permitCopy,
  panCard,
  aadharCard,
  other,
}

enum UploadStatus { pending, success, failed }

enum VerificationStatus { pending, verified, rejected }

// Extensions for display names
extension DocumentTypeExtension on DocumentType {
  String get displayName {
    switch (this) {
      case DocumentType.profilePhoto:
        return 'Profile Photo';
      case DocumentType.driversLicense:
        return "Driver's License";
      case DocumentType.vehicleRegistration:
        return 'Vehicle Registration';
      case DocumentType.vehiclePhoto:
        return 'Vehicle Photo';
      case DocumentType.insuranceCertificate:
        return 'Insurance Certificate';
      case DocumentType.inspectionCertificate:
        return 'Inspection Certificate';
      case DocumentType.backgroundCheck:
        return 'Background Check';
      case DocumentType.bankStatement:
        return 'Bank Statement';
      case DocumentType.taxDocument:
        return 'Tax Document';
      case DocumentType.medicalCertificate:
        return 'Medical Certificate';
      case DocumentType.pucCertificate:
        return 'PUC Certificate';
      case DocumentType.fitnessCard:
        return 'Fitness Card';
      case DocumentType.permitCopy:
        return 'Permit Copy';
      case DocumentType.panCard:
        return 'PAN Card';
      case DocumentType.aadharCard:
        return 'Aadhar Card';
      case DocumentType.other:
        return 'Other';
    }
  }

  String get description {
    switch (this) {
      case DocumentType.profilePhoto:
        return 'Clear photo of yourself';
      case DocumentType.driversLicense:
        return 'Valid driving license';
      case DocumentType.vehicleRegistration:
        return 'RC book of your vehicle';
      case DocumentType.vehiclePhoto:
        return 'Clear photos of your vehicle';
      case DocumentType.insuranceCertificate:
        return 'Valid insurance certificate';
      case DocumentType.inspectionCertificate:
        return 'Vehicle inspection certificate';
      case DocumentType.backgroundCheck:
        return 'Police verification certificate';
      case DocumentType.bankStatement:
        return 'Bank account statement';
      case DocumentType.taxDocument:
        return 'Tax related documents';
      case DocumentType.medicalCertificate:
        return 'Medical fitness certificate';
      case DocumentType.pucCertificate:
        return 'Pollution Under Control certificate';
      case DocumentType.fitnessCard:
        return 'Vehicle fitness certificate';
      case DocumentType.permitCopy:
        return 'Commercial vehicle permit';
      case DocumentType.panCard:
        return 'Permanent Account Number card';
      case DocumentType.aadharCard:
        return 'Unique identification document';
      case DocumentType.other:
        return 'Other supporting documents';
    }
  }

  bool get isRequired {
    switch (this) {
      case DocumentType.profilePhoto:
      case DocumentType.driversLicense:
      case DocumentType.vehicleRegistration:
      case DocumentType.vehiclePhoto:
      case DocumentType.insuranceCertificate:
      case DocumentType.panCard:
      case DocumentType.aadharCard:
        return true;
      default:
        return false;
    }
  }

  bool get hasExpiry {
    switch (this) {
      case DocumentType.driversLicense:
      case DocumentType.vehicleRegistration:
      case DocumentType.insuranceCertificate:
      case DocumentType.inspectionCertificate:
      case DocumentType.medicalCertificate:
      case DocumentType.pucCertificate:
      case DocumentType.fitnessCard:
      case DocumentType.permitCopy:
        return true;
      default:
        return false;
    }
  }
}

extension UploadStatusExtension on UploadStatus {
  String get displayName {
    switch (this) {
      case UploadStatus.pending:
        return 'Pending';
      case UploadStatus.success:
        return 'Uploaded';
      case UploadStatus.failed:
        return 'Failed';
    }
  }
}

extension VerificationStatusExtension on VerificationStatus {
  String get displayName {
    switch (this) {
      case VerificationStatus.pending:
        return 'Pending';
      case VerificationStatus.verified:
        return 'Verified';
      case VerificationStatus.rejected:
        return 'Rejected';
    }
  }
}
