import 'package:flutter/foundation.dart';
import 'package:sga_bojanini/core/files/file_picker_gateway.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';

/// Cuerpo de `POST /sensors` y `PUT /sensors/{id}`.
@immutable
class SensorDraft {
  const SensorDraft({
    required this.zoneId,
    required this.name,
    required this.type,
    required this.unit,
    this.code,
    this.isActive,
  });

  final int zoneId;
  final String name;
  final SensorType type;
  final String unit;

  /// Al editar se envía el actual: sin él el servidor lo regenera a partir
  /// del nombre. Al crear se omite y lo genera el servidor.
  final String? code;

  /// Solo al editar.
  final bool? isActive;

  Json toJson() => {
    'zone_id': zoneId,
    'name': name.trim(),
    'type': type.name,
    'unit': unit.trim(),
    'code': ?code,
    'is_active': ?isActive,
  };
}

/// Certificado de calibración por cargar (multipart).
@immutable
class CalibrationDraft {
  const CalibrationDraft({
    required this.file,
    required this.expiresAt,
    this.calibratedAt,
    this.certificateNumber = '',
    this.laboratory = '',
    this.notes = '',
  });

  /// Prefijo de los campos cuando va junto a la creación del equipo.
  static const sensorPrefix = 'certificate_';

  final PickedFile file;
  final DateTime expiresAt;
  final DateTime? calibratedAt;
  final String certificateNumber;
  final String laboratory;
  final String notes;

  /// Campos de texto (el archivo va aparte como `{prefix}file`).
  Map<String, String> toFields([String prefix = '']) {
    final optional = {
      'certificate_number': certificateNumber.trim(),
      'laboratory': laboratory.trim(),
      'notes': notes.trim(),
    };
    return {
      '${prefix}expires_at': ColombiaTime.formatDate(expiresAt),
      if (calibratedAt != null)
        '${prefix}calibrated_at': ColombiaTime.formatDate(calibratedAt!),
      for (final MapEntry(:key, :value) in optional.entries)
        if (value.isNotEmpty) '$prefix$key': value,
    };
  }
}
