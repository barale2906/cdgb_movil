import 'package:flutter/foundation.dart';

/// Datos de un almacén (`POST`/`PUT /warehouses`).
@immutable
class WarehouseDraft {
  const WarehouseDraft({
    required this.name,
    this.siteId,
    this.code,
    this.address,
    this.description,
    this.isActive,
  });

  final String name;

  /// Sede del almacén. Sin ella el servidor conserva la que tiene o, al
  /// crear, usa la única activa.
  final int? siteId;

  /// Sin él, al crear el servidor lo genera a partir del nombre. La edición
  /// envía el que ya tiene (un servidor anterior lo regeneraría).
  final String? code;
  final String? address;
  final String? description;

  /// Solo al editar; un almacén nuevo nace activo.
  final bool? isActive;

  Map<String, dynamic> toJson() => {
    'name': name,
    'site_id': ?siteId,
    'code': ?code,
    'address': address,
    'description': description,
    'is_active': ?isActive,
  };
}

/// Datos de una zona (`POST`/`PUT /zones`).
@immutable
class ZoneDraft {
  const ZoneDraft({
    required this.warehouseId,
    required this.name,
    required this.code,
    required this.type,
    this.tempMin,
    this.tempMax,
    this.humidityMin,
    this.humidityMax,
    this.description,
  });

  final int warehouseId;
  final String name;
  final String code;
  final String type;
  final double? tempMin;
  final double? tempMax;
  final double? humidityMin;
  final double? humidityMax;
  final String? description;

  Map<String, dynamic> toJson() => {
    'warehouse_id': warehouseId,
    'name': name,
    'code': code,
    'type': type,
    'temp_min': tempMin,
    'temp_max': tempMax,
    'humidity_min': humidityMin,
    'humidity_max': humidityMax,
    'description': description,
  };
}

/// Datos de una ubicación (`POST`/`PUT /locations`).
@immutable
class LocationDraft {
  const LocationDraft({
    required this.zoneId,
    required this.name,
    required this.code,
    this.volumeCm3,
    this.maxWeightKg,
    this.description,
  });

  final int zoneId;
  final String name;
  final String code;
  final double? volumeCm3;
  final double? maxWeightKg;
  final String? description;

  Map<String, dynamic> toJson() => {
    'zone_id': zoneId,
    'name': name,
    'code': code,
    'volume_cm3': volumeCm3,
    'max_weight_kg': maxWeightKg,
    'description': description,
  };
}
