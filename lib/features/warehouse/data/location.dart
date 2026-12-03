import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sga_bojanini/core/utils/json_converters.dart';

part 'location.freezed.dart';
part 'location.g.dart';

/// Ubicación dentro de una zona (`GET /locations/{id}`).
@freezed
abstract class Location with _$Location {
  const factory Location({
    required int id,
    required int zoneId,
    required String name,
    String? code,
    @DoubleConverter() double? volumeCm3,
    @DoubleConverter() double? maxWeightKg,
    String? description,
    @Default(true) bool isActive,
  }) = _Location;

  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);
}
