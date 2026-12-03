import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sga_bojanini/core/utils/json_converters.dart';

part 'control_chart.freezed.dart';
part 'control_chart.g.dart';

/// Lectura marcada dentro del gráfico de control.
@freezed
abstract class ControlPoint with _$ControlPoint {
  const factory ControlPoint({
    required int id,
    @DoubleConverter() double? value,
    String? recordedAt,
    @DoubleConverter() double? deviation,
  }) = _ControlPoint;

  factory ControlPoint.fromJson(Map<String, dynamic> json) =>
      _$ControlPointFromJson(json);
}

/// Control estadístico del periodo (`GET /sensors/{id}/statistics`). Con
/// menos de dos lecturas el servidor no calcula límites ni Cp/Cpk.
@freezed
abstract class ControlChart with _$ControlChart {
  const factory ControlChart({
    @Default(0) int totalReadings,
    @DoubleConverter() double? mean,
    @DoubleConverter() double? stdDev,
    @DoubleConverter() double? ucl,
    @DoubleConverter() double? lcl,
    @DoubleConverter() double? uwl,
    @DoubleConverter() double? lwl,
    @DoubleConverter() double? cp,
    @DoubleConverter() double? cpk,
    @Default(false) bool processCapable,
    @Default(0) int outOfControlCount,
    @Default([]) List<ControlPoint> outOfControlReadings,
    @Default([]) List<ControlPoint> readings,
  }) = _ControlChart;

  const ControlChart._();

  factory ControlChart.fromJson(Map<String, dynamic> json) =>
      _$ControlChartFromJson(json);

  bool get hasLimits => totalReadings >= 2;
}
