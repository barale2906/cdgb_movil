// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'clinical_template.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClinicalTemplate {

 int get id; String get content; int? get medicalServiceId; String? get medicalServiceName; String? get title; bool get isActive;
/// Create a copy of ClinicalTemplate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClinicalTemplateCopyWith<ClinicalTemplate> get copyWith => _$ClinicalTemplateCopyWithImpl<ClinicalTemplate>(this as ClinicalTemplate, _$identity);

  /// Serializes this ClinicalTemplate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClinicalTemplate&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.medicalServiceId, medicalServiceId) || other.medicalServiceId == medicalServiceId)&&(identical(other.medicalServiceName, medicalServiceName) || other.medicalServiceName == medicalServiceName)&&(identical(other.title, title) || other.title == title)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,content,medicalServiceId,medicalServiceName,title,isActive);

@override
String toString() {
  return 'ClinicalTemplate(id: $id, content: $content, medicalServiceId: $medicalServiceId, medicalServiceName: $medicalServiceName, title: $title, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $ClinicalTemplateCopyWith<$Res>  {
  factory $ClinicalTemplateCopyWith(ClinicalTemplate value, $Res Function(ClinicalTemplate) _then) = _$ClinicalTemplateCopyWithImpl;
@useResult
$Res call({
 int id, String content, int? medicalServiceId, String? medicalServiceName, String? title, bool isActive
});




}
/// @nodoc
class _$ClinicalTemplateCopyWithImpl<$Res>
    implements $ClinicalTemplateCopyWith<$Res> {
  _$ClinicalTemplateCopyWithImpl(this._self, this._then);

  final ClinicalTemplate _self;
  final $Res Function(ClinicalTemplate) _then;

/// Create a copy of ClinicalTemplate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? content = null,Object? medicalServiceId = freezed,Object? medicalServiceName = freezed,Object? title = freezed,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,medicalServiceId: freezed == medicalServiceId ? _self.medicalServiceId : medicalServiceId // ignore: cast_nullable_to_non_nullable
as int?,medicalServiceName: freezed == medicalServiceName ? _self.medicalServiceName : medicalServiceName // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ClinicalTemplate].
extension ClinicalTemplatePatterns on ClinicalTemplate {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClinicalTemplate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClinicalTemplate() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClinicalTemplate value)  $default,){
final _that = this;
switch (_that) {
case _ClinicalTemplate():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClinicalTemplate value)?  $default,){
final _that = this;
switch (_that) {
case _ClinicalTemplate() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String content,  int? medicalServiceId,  String? medicalServiceName,  String? title,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClinicalTemplate() when $default != null:
return $default(_that.id,_that.content,_that.medicalServiceId,_that.medicalServiceName,_that.title,_that.isActive);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String content,  int? medicalServiceId,  String? medicalServiceName,  String? title,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _ClinicalTemplate():
return $default(_that.id,_that.content,_that.medicalServiceId,_that.medicalServiceName,_that.title,_that.isActive);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String content,  int? medicalServiceId,  String? medicalServiceName,  String? title,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _ClinicalTemplate() when $default != null:
return $default(_that.id,_that.content,_that.medicalServiceId,_that.medicalServiceName,_that.title,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClinicalTemplate implements ClinicalTemplate {
  const _ClinicalTemplate({required this.id, required this.content, this.medicalServiceId, this.medicalServiceName, this.title, this.isActive = true});
  factory _ClinicalTemplate.fromJson(Map<String, dynamic> json) => _$ClinicalTemplateFromJson(json);

@override final  int id;
@override final  String content;
@override final  int? medicalServiceId;
@override final  String? medicalServiceName;
@override final  String? title;
@override@JsonKey() final  bool isActive;

/// Create a copy of ClinicalTemplate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClinicalTemplateCopyWith<_ClinicalTemplate> get copyWith => __$ClinicalTemplateCopyWithImpl<_ClinicalTemplate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClinicalTemplateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClinicalTemplate&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.medicalServiceId, medicalServiceId) || other.medicalServiceId == medicalServiceId)&&(identical(other.medicalServiceName, medicalServiceName) || other.medicalServiceName == medicalServiceName)&&(identical(other.title, title) || other.title == title)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,content,medicalServiceId,medicalServiceName,title,isActive);

@override
String toString() {
  return 'ClinicalTemplate(id: $id, content: $content, medicalServiceId: $medicalServiceId, medicalServiceName: $medicalServiceName, title: $title, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$ClinicalTemplateCopyWith<$Res> implements $ClinicalTemplateCopyWith<$Res> {
  factory _$ClinicalTemplateCopyWith(_ClinicalTemplate value, $Res Function(_ClinicalTemplate) _then) = __$ClinicalTemplateCopyWithImpl;
@override @useResult
$Res call({
 int id, String content, int? medicalServiceId, String? medicalServiceName, String? title, bool isActive
});




}
/// @nodoc
class __$ClinicalTemplateCopyWithImpl<$Res>
    implements _$ClinicalTemplateCopyWith<$Res> {
  __$ClinicalTemplateCopyWithImpl(this._self, this._then);

  final _ClinicalTemplate _self;
  final $Res Function(_ClinicalTemplate) _then;

/// Create a copy of ClinicalTemplate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? content = null,Object? medicalServiceId = freezed,Object? medicalServiceName = freezed,Object? title = freezed,Object? isActive = null,}) {
  return _then(_ClinicalTemplate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,medicalServiceId: freezed == medicalServiceId ? _self.medicalServiceId : medicalServiceId // ignore: cast_nullable_to_non_nullable
as int?,medicalServiceName: freezed == medicalServiceName ? _self.medicalServiceName : medicalServiceName // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
