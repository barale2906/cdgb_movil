import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sga_bojanini/core/models/named_ref.dart';

part 'warehouse_summary.freezed.dart';
part 'warehouse_summary.g.dart';

/// Datos mínimos de un almacén para el selector global. El módulo de
/// almacenes (fase 2) usa modelos propios con zonas y ubicaciones.
@freezed
abstract class WarehouseSummary with _$WarehouseSummary {
  const factory WarehouseSummary({
    required int id,
    required String name,
    String? code,
    int? siteId,
    NamedRef? site,
    String? address,
    String? description,
    @Default(true) bool isActive,
  }) = _WarehouseSummary;

  factory WarehouseSummary.fromJson(Map<String, dynamic> json) =>
      _$WarehouseSummaryFromJson(json);
}
