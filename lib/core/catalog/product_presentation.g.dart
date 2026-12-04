// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_presentation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductPresentation _$ProductPresentationFromJson(Map<String, dynamic> json) =>
    _ProductPresentation(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String?,
      parentId: (json['parent_id'] as num?)?.toInt(),
      unitsOfMeasureId: (json['units_of_measure_id'] as num?)?.toInt(),
      quantityPerParent: (json['quantity_per_parent'] as num?)?.toInt(),
      factorToBase: const DoubleConverter().fromJson(json['factor_to_base']),
      level: (json['level'] as num?)?.toInt() ?? 1,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      isPurchaseDefault: json['is_purchase_default'] as bool? ?? false,
    );

Map<String, dynamic> _$ProductPresentationToJson(
  _ProductPresentation instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'code': instance.code,
  'parent_id': instance.parentId,
  'units_of_measure_id': instance.unitsOfMeasureId,
  'quantity_per_parent': instance.quantityPerParent,
  'factor_to_base': const DoubleConverter().toJson(instance.factorToBase),
  'level': instance.level,
  'sort_order': instance.sortOrder,
  'is_active': instance.isActive,
  'is_purchase_default': instance.isPurchaseDefault,
};
