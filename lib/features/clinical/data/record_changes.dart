import 'package:flutter/foundation.dart';

/// Datos que se corrigen en un registro de procedimiento
/// (`PUT /patient-procedure-records/{id}`).
@immutable
class RecordChanges {
  const RecordChanges({
    required this.medicalServiceId,
    required this.patientExternalId,
    required this.patientDocument,
    required this.patientFirstName,
    required this.patientLastName,
    required this.quantity,
    required this.unitPrice,
    required this.serviceDate,
    required this.isActive,
    this.notes,
  });

  final int medicalServiceId;
  final String patientExternalId;
  final String patientDocument;
  final String patientFirstName;
  final String patientLastName;
  final double quantity;
  final double unitPrice;

  /// `AAAA-MM-DD`, nunca futura.
  final String serviceDate;
  final bool isActive;

  /// Notas que reemplazan las guardadas. El servidor no las devuelve, así que
  /// solo viajan si se escriben: enviarlas vacías las borraría.
  final String? notes;

  Map<String, Object?> toJson() => {
    'medical_service_id': medicalServiceId,
    'patient_external_id': patientExternalId,
    'patient_document': patientDocument,
    'patient_first_name': patientFirstName,
    'patient_last_name': patientLastName,
    'quantity': quantity,
    'unit_price': unitPrice,
    'service_date': serviceDate,
    'is_active': isActive,
    'notes': ?notes,
  };
}
