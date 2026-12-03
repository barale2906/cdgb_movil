// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'control_chart.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ControlPoint _$ControlPointFromJson(Map<String, dynamic> json) =>
    _ControlPoint(
      id: (json['id'] as num).toInt(),
      value: const DoubleConverter().fromJson(json['value']),
      recordedAt: json['recorded_at'] as String?,
      deviation: const DoubleConverter().fromJson(json['deviation']),
    );

Map<String, dynamic> _$ControlPointToJson(_ControlPoint instance) =>
    <String, dynamic>{
      'id': instance.id,
      'value': const DoubleConverter().toJson(instance.value),
      'recorded_at': instance.recordedAt,
      'deviation': const DoubleConverter().toJson(instance.deviation),
    };

_ControlChart _$ControlChartFromJson(Map<String, dynamic> json) =>
    _ControlChart(
      totalReadings: (json['total_readings'] as num?)?.toInt() ?? 0,
      mean: const DoubleConverter().fromJson(json['mean']),
      stdDev: const DoubleConverter().fromJson(json['std_dev']),
      ucl: const DoubleConverter().fromJson(json['ucl']),
      lcl: const DoubleConverter().fromJson(json['lcl']),
      uwl: const DoubleConverter().fromJson(json['uwl']),
      lwl: const DoubleConverter().fromJson(json['lwl']),
      cp: const DoubleConverter().fromJson(json['cp']),
      cpk: const DoubleConverter().fromJson(json['cpk']),
      processCapable: json['process_capable'] as bool? ?? false,
      outOfControlCount: (json['out_of_control_count'] as num?)?.toInt() ?? 0,
      outOfControlReadings:
          (json['out_of_control_readings'] as List<dynamic>?)
              ?.map((e) => ControlPoint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      readings:
          (json['readings'] as List<dynamic>?)
              ?.map((e) => ControlPoint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ControlChartToJson(_ControlChart instance) =>
    <String, dynamic>{
      'total_readings': instance.totalReadings,
      'mean': const DoubleConverter().toJson(instance.mean),
      'std_dev': const DoubleConverter().toJson(instance.stdDev),
      'ucl': const DoubleConverter().toJson(instance.ucl),
      'lcl': const DoubleConverter().toJson(instance.lcl),
      'uwl': const DoubleConverter().toJson(instance.uwl),
      'lwl': const DoubleConverter().toJson(instance.lwl),
      'cp': const DoubleConverter().toJson(instance.cp),
      'cpk': const DoubleConverter().toJson(instance.cpk),
      'process_capable': instance.processCapable,
      'out_of_control_count': instance.outOfControlCount,
      'out_of_control_readings': instance.outOfControlReadings
          .map((e) => e.toJson())
          .toList(),
      'readings': instance.readings.map((e) => e.toJson()).toList(),
    };
