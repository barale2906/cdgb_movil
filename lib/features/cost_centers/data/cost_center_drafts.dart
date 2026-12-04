import 'package:flutter/foundation.dart';

/// Datos de un centro de costo. El `PUT` los reemplaza todos.
@immutable
class CostCenterDraft {
  const CostCenterDraft({
    required this.code,
    required this.name,
    required this.isExternal,
    this.description,
    this.isActive = true,
  });

  final String code;
  final String name;

  /// Externo (pacientes) o interno (áreas).
  final bool isExternal;
  final String? description;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'code': code,
    'name': name,
    'type': isExternal ? 'external' : 'internal',
    'description': description,
    'is_active': isActive,
  };
}

/// Datos de un servicio (sin [parentId]) o de un procedimiento. El tipo no se
/// puede cambiar después de crearlo.
@immutable
class ServiceDraft {
  const ServiceDraft({
    required this.code,
    required this.name,
    this.parentId,
    this.externalCode,
    this.description,
    this.isActive = true,
  });

  final String code;
  final String name;
  final int? parentId;
  final String? externalCode;
  final String? description;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'type': parentId == null ? 'service' : 'procedure',
    'parent_id': parentId,
    'code': code,
    'external_code': externalCode,
    'name': name,
    'description': description,
    'is_active': isActive,
  };
}

/// Tarifa de un procedimiento. Fechas en `AAAA-MM-DD`.
@immutable
class PriceDraft {
  const PriceDraft({
    required this.unitPrice,
    required this.effectiveFrom,
    this.effectiveTo,
    this.notes,
    this.isActive = true,
  });

  final double unitPrice;
  final String effectiveFrom;
  final String? effectiveTo;
  final String? notes;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'unit_price': unitPrice,
    'effective_from': effectiveFrom,
    'effective_to': effectiveTo,
    'notes': notes,
    'is_active': isActive,
  };
}

/// Plantilla de evolución. El servicio solo se elige al crearla.
@immutable
class TemplateDraft {
  const TemplateDraft({
    required this.title,
    required this.content,
    this.serviceId,
    this.isActive,
  });

  final int? serviceId;
  final String title;

  /// HTML, como lo guarda el web.
  final String content;

  /// Solo al editar.
  final bool? isActive;

  Map<String, Object?> toJson() => {
    'medical_service_id': ?serviceId,
    'title': title,
    'content': content,
    'is_active': ?isActive,
  };
}
