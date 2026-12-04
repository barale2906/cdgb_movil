import 'package:flutter/foundation.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';

/// Listas de referencia del catálogo, con su ruta en la API.
enum CatalogKind {
  categories('/categories'),
  units('/units-of-measure'),
  classifications('/product-classifications'),
  presentations('/presentations')
  ;

  const CatalogKind(this.path);

  final String path;
}

/// Datos para crear o editar un registro de una de esas listas.
@immutable
sealed class CatalogDraft {
  const CatalogDraft();

  CatalogKind get kind;

  Map<String, dynamic> toJson();
}

final class CategoryDraft extends CatalogDraft {
  const CategoryDraft({
    required this.name,
    required this.code,
    this.parentId,
    this.description,
    this.isActive,
  });

  final String name;
  final String code;
  final int? parentId;
  final String? description;

  /// Solo al editar; una categoría nueva nace activa.
  final bool? isActive;

  @override
  CatalogKind get kind => CatalogKind.categories;

  @override
  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'parent_id': parentId,
    'description': description,
    'is_active': ?isActive,
  };
}

final class UnitDraft extends CatalogDraft {
  const UnitDraft({
    required this.name,
    required this.abbreviation,
    this.isBase = false,
    this.isActive,
  });

  final String name;
  final String abbreviation;
  final bool isBase;
  final bool? isActive;

  @override
  CatalogKind get kind => CatalogKind.units;

  @override
  Map<String, dynamic> toJson() => {
    'name': name,
    'abbreviation': abbreviation,
    'is_base': isBase,
    'is_active': ?isActive,
  };
}

/// El servidor no permite activar ni desactivar clasificaciones.
final class ClassificationDraft extends CatalogDraft {
  const ClassificationDraft({
    required this.name,
    required this.code,
    this.description,
    this.flags = const {},
  });

  final String name;
  final String code;
  final String? description;
  final Set<ClassificationFlag> flags;

  @override
  CatalogKind get kind => CatalogKind.classifications;

  @override
  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'description': description,
    // Se envían todas: la que falte el servidor la toma como desactivada.
    for (final flag in ClassificationFlag.values)
      flag.apiKey: flags.contains(flag),
  };
}

/// Empaque (caja, blíster…). El nivel y el factor se derivan de la
/// presentación superior, si la hay.
final class PresentationDraft extends CatalogDraft {
  const PresentationDraft({
    required this.name,
    required this.code,
    required this.unitId,
    required this.factorToBase,
    this.parentId,
    this.quantityPerParent,
    this.level = 1,
    this.sortOrder = 0,
    this.isActive,
  });

  final String name;
  final String code;
  final int unitId;
  final int factorToBase;
  final int? parentId;

  /// Cuántas caben en una de la superior.
  final int? quantityPerParent;
  final int level;
  final int sortOrder;

  /// Solo al editar.
  final bool? isActive;

  @override
  CatalogKind get kind => CatalogKind.presentations;

  @override
  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'units_of_measure_id': unitId,
    // Se envían aunque sean nulos: así se vuelve al primer nivel.
    'parent_id': parentId,
    'quantity_per_parent': quantityPerParent,
    'factor_to_base': factorToBase,
    'level': level,
    'sort_order': sortOrder,
    'is_active': ?isActive,
  };
}
