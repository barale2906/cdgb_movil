// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductCategory _$ProductCategoryFromJson(Map<String, dynamic> json) =>
    _ProductCategory(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      parentId: (json['parent_id'] as num?)?.toInt(),
      code: json['code'] as String?,
      description: json['description'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$ProductCategoryToJson(_ProductCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'parent_id': instance.parentId,
      'code': instance.code,
      'description': instance.description,
      'is_active': instance.isActive,
    };

_UnitOfMeasure _$UnitOfMeasureFromJson(Map<String, dynamic> json) =>
    _UnitOfMeasure(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      abbreviation: json['abbreviation'] as String,
      isBase: json['is_base'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$UnitOfMeasureToJson(_UnitOfMeasure instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'abbreviation': instance.abbreviation,
      'is_base': instance.isBase,
      'is_active': instance.isActive,
    };

_ProductClassification _$ProductClassificationFromJson(
  Map<String, dynamic> json,
) => _ProductClassification(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  code: json['code'] as String,
  description: json['description'] as String?,
  hasSanitaryRegistration: json['has_sanitary_registration'] as bool? ?? false,
  hasConcentration: json['has_concentration'] as bool? ?? false,
  hasRiskLevel: json['has_risk_level'] as bool? ?? false,
  hasPharmaFields: json['has_pharma_fields'] as bool? ?? false,
  hasDeviceFields: json['has_device_fields'] as bool? ?? false,
  hasLabBrand: json['has_lab_brand'] as bool? ?? false,
);

Map<String, dynamic> _$ProductClassificationToJson(
  _ProductClassification instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'code': instance.code,
  'description': instance.description,
  'has_sanitary_registration': instance.hasSanitaryRegistration,
  'has_concentration': instance.hasConcentration,
  'has_risk_level': instance.hasRiskLevel,
  'has_pharma_fields': instance.hasPharmaFields,
  'has_device_fields': instance.hasDeviceFields,
  'has_lab_brand': instance.hasLabBrand,
};
