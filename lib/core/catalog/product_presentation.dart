import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sga_bojanini/core/utils/json_converters.dart';

part 'product_presentation.freezed.dart';
part 'product_presentation.g.dart';

/// Presentación de un producto (caja, blíster…) con su factor a unidad base.
@freezed
abstract class ProductPresentation with _$ProductPresentation {
  const factory ProductPresentation({
    required int id,
    required String name,
    String? code,
    int? parentId,
    int? unitsOfMeasureId,
    int? quantityPerParent,
    @DoubleConverter() double? factorToBase,
    @Default(1) int level,
    @Default(0) int sortOrder,
    @Default(true) bool isActive,

    /// Solo llega en las presentaciones de un producto.
    @Default(false) bool isPurchaseDefault,
  }) = _ProductPresentation;

  factory ProductPresentation.fromJson(Map<String, dynamic> json) =>
      _$ProductPresentationFromJson(json);
}
