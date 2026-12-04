import 'package:flutter/foundation.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';

/// Un componente de la receta de un kit, tal como se edita.
@immutable
class KitLine {
  const KitLine({
    required this.componentId,
    required this.name,
    required this.quantity,
    this.notes,
  });

  KitLine.from(KitComponent component)
    : componentId = component.componentGenericId ?? component.component!.id,
      name = component.component?.name ?? '',
      quantity = component.quantityPerKit?.round() ?? 1,
      notes = component.notes;

  final int componentId;
  final String name;

  /// El servidor solo admite cantidades enteras.
  final int quantity;
  final String? notes;

  KitLine withQuantity(int value) => KitLine(
    componentId: componentId,
    name: name,
    quantity: value,
    notes: notes,
  );

  Map<String, dynamic> toJson(int position) => {
    'component_generic_id': componentId,
    'quantity_per_kit': quantity,
    'sort_order': position,
    'notes': notes,
  };
}

/// Datos de un producto. El `PUT` reemplaza el producto entero, así que se
/// envían todos los campos.
@immutable
class ProductDraft {
  const ProductDraft({
    required this.type,
    required this.name,
    required this.categoryId,
    required this.baseUnitId,
    this.classificationId,
    this.description,
    this.concentration,
    this.pharmaceuticalForm,
    this.volumeCm3,
    this.weightKg,
    this.requiresColdChain = false,
    this.minStock = 0,
    this.maxStock = 0,
    this.reorderPoint = 0,
    this.reorderQuantity = 0,
    this.isActive,
    this.components,
  });

  final ProductType type;
  final String name;
  final int categoryId;
  final int baseUnitId;
  final int? classificationId;
  final String? description;
  final String? concentration;
  final String? pharmaceuticalForm;
  final double? volumeCm3;
  final double? weightKg;
  final bool requiresColdChain;
  final int minStock;
  final int maxStock;
  final int reorderPoint;
  final int reorderQuantity;

  /// Solo al editar.
  final bool? isActive;

  /// Receta; solo al crear un kit.
  final List<KitLine>? components;

  Map<String, dynamic> toJson() => {
    'product_type': type.name,
    'name': name,
    'category_id': categoryId,
    'base_unit_id': baseUnitId,
    'classification_id': classificationId,
    'description': description,
    'concentration': concentration,
    'pharmaceutical_form': pharmaceuticalForm,
    'volume_cm3': volumeCm3,
    'weight_kg': weightKg,
    'requires_cold_chain': requiresColdChain,
    'min_stock': minStock,
    'max_stock': maxStock,
    'reorder_point': reorderPoint,
    'reorder_quantity': reorderQuantity,
    'is_active': ?isActive,
    if (components case final lines?)
      'components': [
        for (final (index, line) in lines.indexed) line.toJson(index),
      ],
  };
}

@immutable
class VariantDraft {
  const VariantDraft({
    required this.labBrand,
    this.brandSku,
    this.commercialPresentation,
    this.serieReference,
    this.usefulLife,
    this.riskLevel,
    this.isActive,
  });

  final String labBrand;
  final String? brandSku;
  final String? commercialPresentation;
  final String? serieReference;
  final String? usefulLife;
  final String? riskLevel;

  /// Solo al editar.
  final bool? isActive;

  Map<String, dynamic> toJson() => {
    'lab_brand': labBrand,
    'brand_sku': brandSku,
    'commercial_presentation': commercialPresentation,
    'serie_reference': serieReference,
    'useful_life': usefulLife,
    'risk_level': riskLevel,
    'is_active': ?isActive,
  };
}

@immutable
class RegistrationDraft {
  const RegistrationDraft({
    required this.number,
    required this.expiryDate,
    required this.isActive,
  });

  final String number;
  final DateTime expiryDate;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'registration_number': number,
    'expiry_date': ColombiaTime.formatDate(expiryDate),
    'is_active': isActive,
  };
}
