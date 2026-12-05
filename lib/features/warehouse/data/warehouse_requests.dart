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
    this.zones = const [],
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

  /// Solo al crear: zonas y ubicaciones que nacen con el almacén.
  final List<ZoneDraft> zones;

  Map<String, dynamic> toJson() => {
    'name': name,
    'site_id': ?siteId,
    'code': ?code,
    'address': address,
    'description': description,
    'is_active': ?isActive,
    if (zones.isNotEmpty) 'zones': [for (final zone in zones) zone.toJson()],
  };
}

/// Datos de una zona (`POST`/`PUT /zones`, o dentro de un almacén nuevo).
@immutable
class ZoneDraft {
  const ZoneDraft({
    required this.name,
    required this.code,
    required this.type,
    this.warehouseId,
    this.tempMin,
    this.tempMax,
    this.humidityMin,
    this.humidityMax,
    this.description,
    this.locations = const [],
  });

  /// Sin él, la zona viaja dentro del almacén que se está creando.
  final int? warehouseId;
  final String name;
  final String code;
  final String type;
  final double? tempMin;
  final double? tempMax;
  final double? humidityMin;
  final double? humidityMax;
  final String? description;

  /// Solo dentro de un almacén nuevo.
  final List<LocationDraft> locations;

  Map<String, dynamic> toJson() => {
    'warehouse_id': ?warehouseId,
    'name': name,
    'code': code,
    'type': type,
    'temp_min': tempMin,
    'temp_max': tempMax,
    'humidity_min': humidityMin,
    'humidity_max': humidityMax,
    'description': description,
    if (locations.isNotEmpty)
      'locations': [for (final location in locations) location.toJson()],
  };
}

/// Datos de una ubicación (`POST`/`PUT /locations`, o dentro de una zona
/// nueva).
@immutable
class LocationDraft {
  const LocationDraft({
    required this.name,
    required this.code,
    this.zoneId,
    this.volumeCm3,
    this.maxWeightKg,
    this.description,
  });

  /// Sin él, la ubicación viaja dentro de su zona nueva.
  final int? zoneId;
  final String name;
  final String code;
  final double? volumeCm3;
  final double? maxWeightKg;
  final String? description;

  Map<String, dynamic> toJson() => {
    'zone_id': ?zoneId,
    'name': name,
    'code': code,
    'volume_cm3': volumeCm3,
    'max_weight_kg': maxWeightKg,
    'description': description,
  };
}
