// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'site.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Site _$SiteFromJson(Map<String, dynamic> json) => _Site(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  address: json['address'] as String?,
  isActive: json['is_active'] as bool? ?? true,
  warehousesCount: (json['warehouses_count'] as num?)?.toInt() ?? 0,
  assetsCount: (json['assets_count'] as num?)?.toInt() ?? 0,
  places:
      (json['places'] as List<dynamic>?)
          ?.map((e) => SitePlace.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$SiteToJson(_Site instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'address': instance.address,
  'is_active': instance.isActive,
  'warehouses_count': instance.warehousesCount,
  'assets_count': instance.assetsCount,
  'places': instance.places.map((e) => e.toJson()).toList(),
};

_SitePlace _$SitePlaceFromJson(Map<String, dynamic> json) => _SitePlace(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  isActive: json['is_active'] as bool? ?? true,
  assetsCount: (json['assets_count'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SitePlaceToJson(_SitePlace instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'is_active': instance.isActive,
      'assets_count': instance.assetsCount,
    };
