// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_signatures.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PendingSummary _$PendingSummaryFromJson(Map<String, dynamic> json) =>
    _PendingSummary(
      total: (json['total'] as num?)?.toInt() ?? 0,
      warning: (json['warning'] as num?)?.toInt() ?? 0,
      overdue: (json['overdue'] as num?)?.toInt() ?? 0,
      assignedToMe: (json['assigned_to_me'] as num?)?.toInt() ?? 0,
      warningDays: (json['warning_days'] as num?)?.toInt() ?? 20,
      overdueDays: (json['overdue_days'] as num?)?.toInt() ?? 30,
    );

Map<String, dynamic> _$PendingSummaryToJson(_PendingSummary instance) =>
    <String, dynamic>{
      'total': instance.total,
      'warning': instance.warning,
      'overdue': instance.overdue,
      'assigned_to_me': instance.assignedToMe,
      'warning_days': instance.warningDays,
      'overdue_days': instance.overdueDays,
    };
