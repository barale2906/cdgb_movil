import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/utils/json_converters.dart';

part 'supplier_variant.freezed.dart';
part 'supplier_variant.g.dart';

/// Condiciones con las que un proveedor suministra una variante.
@freezed
abstract class SupplierTerms with _$SupplierTerms {
  const factory SupplierTerms({
    String? supplierSku,
    int? productPresentationId,
    @Default(0) int leadTimeDays,
    @DoubleConverter() double? unitPrice,
    @Default(false) bool isPreferred,
  }) = _SupplierTerms;

  factory SupplierTerms.fromJson(Map<String, dynamic> json) =>
      _$SupplierTermsFromJson(json);
}

/// Una variante que suministra un proveedor.
@freezed
abstract class SupplierVariant with _$SupplierVariant {
  const factory SupplierVariant({
    required int id,
    required SupplierTerms pivot,
    String? labBrand,
    String? brandSku,
    @Default(true) bool isActive,
    KitComponentProduct? generic,
  }) = _SupplierVariant;

  factory SupplierVariant.fromJson(Map<String, dynamic> json) =>
      _$SupplierVariantFromJson(json);
}
