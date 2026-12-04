// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supplier_variant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SupplierTerms _$SupplierTermsFromJson(Map<String, dynamic> json) =>
    _SupplierTerms(
      supplierSku: json['supplier_sku'] as String?,
      productPresentationId: (json['product_presentation_id'] as num?)?.toInt(),
      leadTimeDays: (json['lead_time_days'] as num?)?.toInt() ?? 0,
      unitPrice: const DoubleConverter().fromJson(json['unit_price']),
      isPreferred: json['is_preferred'] as bool? ?? false,
    );

Map<String, dynamic> _$SupplierTermsToJson(_SupplierTerms instance) =>
    <String, dynamic>{
      'supplier_sku': instance.supplierSku,
      'product_presentation_id': instance.productPresentationId,
      'lead_time_days': instance.leadTimeDays,
      'unit_price': const DoubleConverter().toJson(instance.unitPrice),
      'is_preferred': instance.isPreferred,
    };

_SupplierVariant _$SupplierVariantFromJson(Map<String, dynamic> json) =>
    _SupplierVariant(
      id: (json['id'] as num).toInt(),
      pivot: SupplierTerms.fromJson(json['pivot'] as Map<String, dynamic>),
      labBrand: json['lab_brand'] as String?,
      brandSku: json['brand_sku'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      generic: json['generic'] == null
          ? null
          : KitComponentProduct.fromJson(
              json['generic'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$SupplierVariantToJson(_SupplierVariant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pivot': instance.pivot.toJson(),
      'lab_brand': instance.labBrand,
      'brand_sku': instance.brandSku,
      'is_active': instance.isActive,
      'generic': instance.generic?.toJson(),
    };
