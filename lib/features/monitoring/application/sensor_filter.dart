import 'package:flutter/foundation.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';

/// Filtros de la lista de equipos (se aplican sobre lo ya descargado, como
/// en el web).
@immutable
class SensorFilter {
  const SensorFilter({
    this.warehouseId,
    this.zoneId,
    this.type,
    this.calibration,
  });

  final int? warehouseId;
  final int? zoneId;
  final SensorType? type;

  /// `valid`, `expiring`, `expired` o `missing`.
  final String? calibration;

  int get activeCount =>
      [warehouseId, zoneId, type, calibration].nonNulls.length;

  List<Sensor> apply(List<Sensor> sensors) => [
    for (final sensor in sensors)
      if (_matches(sensor)) sensor,
  ];

  bool _matches(Sensor sensor) =>
      (warehouseId == null || sensor.zone?.warehouseId == warehouseId) &&
      (zoneId == null || sensor.zone?.id == zoneId) &&
      (type == null || sensor.type == type) &&
      (calibration == null || sensor.calibration?.status == calibration);

  /// Cambiar de almacén descarta la zona elegida (pertenece al anterior).
  SensorFilter withWarehouse(int? id) =>
      SensorFilter(warehouseId: id, type: type, calibration: calibration);

  SensorFilter withZone(int? id) => SensorFilter(
    warehouseId: warehouseId,
    zoneId: id,
    type: type,
    calibration: calibration,
  );

  SensorFilter withType(SensorType? value) => SensorFilter(
    warehouseId: warehouseId,
    zoneId: zoneId,
    type: value,
    calibration: calibration,
  );

  SensorFilter withCalibration(String? value) => SensorFilter(
    warehouseId: warehouseId,
    zoneId: zoneId,
    type: type,
    calibration: value,
  );
}
