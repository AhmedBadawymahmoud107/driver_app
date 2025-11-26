// lib/app/models/shipment_enums.dart

enum PaymentStatus {
  pending,
  paid,
  partiallyPaid,
  refunded,
  failed,
}

enum ShipmentStatusFilter {
  all,
  active,
  completed,
  cancelled,
}

extension PaymentStatusExtension on PaymentStatus {
  String get displayName {
    switch (this) {
      case PaymentStatus.pending:
        return 'قيد الانتظار';
      case PaymentStatus.paid:
        return 'مدفوع';
      case PaymentStatus.partiallyPaid:
        return 'مدفوع جزئياً';
      case PaymentStatus.refunded:
        return 'مسترد';
      case PaymentStatus.failed:
        return 'فشل';
    }
  }
}