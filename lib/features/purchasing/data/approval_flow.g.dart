// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_flow.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApprovalStep _$ApprovalStepFromJson(Map<String, dynamic> json) =>
    _ApprovalStep(
      stepOrder: (json['step_order'] as num).toInt(),
      roleId: (json['role_id'] as num).toInt(),
      isRequired: json['is_required'] as bool? ?? true,
      role: json['role'] == null
          ? null
          : NamedRef.fromJson(json['role'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ApprovalStepToJson(_ApprovalStep instance) =>
    <String, dynamic>{
      'step_order': instance.stepOrder,
      'role_id': instance.roleId,
      'is_required': instance.isRequired,
      'role': instance.role?.toJson(),
    };

_ApprovalFlow _$ApprovalFlowFromJson(Map<String, dynamic> json) =>
    _ApprovalFlow(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      entityType: json['entity_type'] as String,
      conditions: json['conditions'] == null
          ? const <String, dynamic>{}
          : _conditionsFromJson(json['conditions']),
      isActive: json['is_active'] as bool? ?? true,
      steps:
          (json['steps'] as List<dynamic>?)
              ?.map((e) => ApprovalStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ApprovalFlowToJson(_ApprovalFlow instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'entity_type': instance.entityType,
      'conditions': instance.conditions,
      'is_active': instance.isActive,
      'steps': instance.steps.map((e) => e.toJson()).toList(),
    };
