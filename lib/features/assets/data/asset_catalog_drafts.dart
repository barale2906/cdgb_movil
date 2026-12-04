import 'package:flutter/foundation.dart';
import 'package:sga_bojanini/features/assets/data/asset_enums.dart';

/// Categoría de activos para crear o editar. El servidor reemplaza todos los
/// datos: se envían completos.
@immutable
class CategoryDraft {
  const CategoryDraft({
    required this.code,
    required this.name,
    required this.assetType,
    required this.isActive,
    this.description,
  });

  final String code;
  final String name;
  final AssetType assetType;
  final String? description;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'code': code,
    'name': name,
    'asset_type': assetType.value,
    'description': description,
    'is_active': isActive,
  };
}

/// Sede para crear o editar.
@immutable
class SiteDraft {
  const SiteDraft({required this.name, required this.isActive, this.address});

  final String name;
  final String? address;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'name': name,
    'address': address,
    'is_active': isActive,
  };
}

/// Sitio (lugar dentro de una sede) para crear o editar.
@immutable
class PlaceDraft {
  const PlaceDraft({
    required this.siteId,
    required this.name,
    required this.isActive,
  });

  final int siteId;
  final String name;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'site_id': siteId,
    'name': name,
    'is_active': isActive,
  };
}
