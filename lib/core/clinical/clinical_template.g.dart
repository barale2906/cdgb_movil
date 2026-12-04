// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clinical_template.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClinicalTemplate _$ClinicalTemplateFromJson(Map<String, dynamic> json) =>
    _ClinicalTemplate(
      id: (json['id'] as num).toInt(),
      content: json['content'] as String,
      medicalServiceId: (json['medical_service_id'] as num?)?.toInt(),
      medicalServiceName: json['medical_service_name'] as String?,
      title: json['title'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$ClinicalTemplateToJson(_ClinicalTemplate instance) =>
    <String, dynamic>{
      'id': instance.id,
      'content': instance.content,
      'medical_service_id': instance.medicalServiceId,
      'medical_service_name': instance.medicalServiceName,
      'title': instance.title,
      'is_active': instance.isActive,
    };
