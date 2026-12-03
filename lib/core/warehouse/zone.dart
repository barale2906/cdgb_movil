import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sga_bojanini/core/utils/json_converters.dart';

part 'zone.freezed.dart';
part 'zone.g.dart';

/// Zona de un almacén con las condiciones que debe cumplir (`GET /zones`).
@freezed
abstract class Zone with _$Zone {
  const factory Zone({
    required int id,
    required int warehouseId,
    required String name,
    String? code,
    String? type,
    String? description,
    @DoubleConverter() double? tempMin,
    @DoubleConverter() double? tempMax,
    @DoubleConverter() double? humidityMin,
    @DoubleConverter() double? humidityMax,
    @Default(true) bool isActive,
  }) = _Zone;

  factory Zone.fromJson(Map<String, dynamic> json) => _$ZoneFromJson(json);
}
