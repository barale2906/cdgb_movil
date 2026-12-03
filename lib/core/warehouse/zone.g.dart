// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'zone.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Zone _$ZoneFromJson(Map<String, dynamic> json) => _Zone(
  id: (json['id'] as num).toInt(),
  warehouseId: (json['warehouse_id'] as num).toInt(),
  name: json['name'] as String,
  code: json['code'] as String?,
  type: json['type'] as String?,
  description: json['description'] as String?,
  tempMin: const DoubleConverter().fromJson(json['temp_min']),
  tempMax: const DoubleConverter().fromJson(json['temp_max']),
  humidityMin: const DoubleConverter().fromJson(json['humidity_min']),
  humidityMax: const DoubleConverter().fromJson(json['humidity_max']),
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$ZoneToJson(_Zone instance) => <String, dynamic>{
  'id': instance.id,
  'warehouse_id': instance.warehouseId,
  'name': instance.name,
  'code': instance.code,
  'type': instance.type,
  'description': instance.description,
  'temp_min': const DoubleConverter().toJson(instance.tempMin),
  'temp_max': const DoubleConverter().toJson(instance.tempMax),
  'humidity_min': const DoubleConverter().toJson(instance.humidityMin),
  'humidity_max': const DoubleConverter().toJson(instance.humidityMax),
  'is_active': instance.isActive,
};
