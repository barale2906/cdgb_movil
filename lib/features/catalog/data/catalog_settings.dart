import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_settings.freezed.dart';
part 'catalog_settings.g.dart';

/// Categoría de productos; puede colgar de otra.
@freezed
abstract class ProductCategory with _$ProductCategory {
  const factory ProductCategory({
    required int id,
    required String name,
    int? parentId,
    String? code,
    String? description,
    @Default(true) bool isActive,
  }) = _ProductCategory;

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      _$ProductCategoryFromJson(json);
}

@freezed
abstract class UnitOfMeasure with _$UnitOfMeasure {
  const factory UnitOfMeasure({
    required int id,
    required String name,
    required String abbreviation,
    @Default(false) bool isBase,
    @Default(true) bool isActive,
  }) = _UnitOfMeasure;

  factory UnitOfMeasure.fromJson(Map<String, dynamic> json) =>
      _$UnitOfMeasureFromJson(json);
}

/// Dato que una clasificación pide a sus productos.
enum ClassificationFlag {
  sanitaryRegistration('has_sanitary_registration'),
  concentration('has_concentration'),
  riskLevel('has_risk_level'),
  pharmaFields('has_pharma_fields'),
  deviceFields('has_device_fields'),
  labBrand('has_lab_brand')
  ;

  const ClassificationFlag(this.apiKey);

  final String apiKey;
}

@freezed
abstract class ProductClassification with _$ProductClassification {
  const factory ProductClassification({
    required int id,
    required String name,
    required String code,
    String? description,
    @Default(false) bool hasSanitaryRegistration,
    @Default(false) bool hasConcentration,
    @Default(false) bool hasRiskLevel,
    @Default(false) bool hasPharmaFields,
    @Default(false) bool hasDeviceFields,
    @Default(false) bool hasLabBrand,
  }) = _ProductClassification;

  const ProductClassification._();

  factory ProductClassification.fromJson(Map<String, dynamic> json) =>
      _$ProductClassificationFromJson(json);

  Set<ClassificationFlag> get flags => {
    if (hasSanitaryRegistration) ClassificationFlag.sanitaryRegistration,
    if (hasConcentration) ClassificationFlag.concentration,
    if (hasRiskLevel) ClassificationFlag.riskLevel,
    if (hasPharmaFields) ClassificationFlag.pharmaFields,
    if (hasDeviceFields) ClassificationFlag.deviceFields,
    if (hasLabBrand) ClassificationFlag.labBrand,
  };
}
