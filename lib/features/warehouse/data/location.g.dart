// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Location _$LocationFromJson(Map<String, dynamic> json) => _Location(
  id: (json['id'] as num).toInt(),
  zoneId: (json['zone_id'] as num).toInt(),
  name: json['name'] as String,
  code: json['code'] as String?,
  volumeCm3: const DoubleConverter().fromJson(json['volume_cm3']),
  maxWeightKg: const DoubleConverter().fromJson(json['max_weight_kg']),
  description: json['description'] as String?,
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$LocationToJson(_Location instance) => <String, dynamic>{
  'id': instance.id,
  'zone_id': instance.zoneId,
  'name': instance.name,
  'code': instance.code,
  'volume_cm3': const DoubleConverter().toJson(instance.volumeCm3),
  'max_weight_kg': const DoubleConverter().toJson(instance.maxWeightKg),
  'description': instance.description,
  'is_active': instance.isActive,
};
