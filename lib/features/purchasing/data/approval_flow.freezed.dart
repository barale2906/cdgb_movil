// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'approval_flow.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApprovalStep {

 int get stepOrder; int get roleId; bool get isRequired; NamedRef? get role;
/// Create a copy of ApprovalStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApprovalStepCopyWith<ApprovalStep> get copyWith => _$ApprovalStepCopyWithImpl<ApprovalStep>(this as ApprovalStep, _$identity);

  /// Serializes this ApprovalStep to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApprovalStep&&(identical(other.stepOrder, stepOrder) || other.stepOrder == stepOrder)&&(identical(other.roleId, roleId) || other.roleId == roleId)&&(identical(other.isRequired, isRequired) || other.isRequired == isRequired)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stepOrder,roleId,isRequired,role);

@override
String toString() {
  return 'ApprovalStep(stepOrder: $stepOrder, roleId: $roleId, isRequired: $isRequired, role: $role)';
}


}

/// @nodoc
abstract mixin class $ApprovalStepCopyWith<$Res>  {
  factory $ApprovalStepCopyWith(ApprovalStep value, $Res Function(ApprovalStep) _then) = _$ApprovalStepCopyWithImpl;
@useResult
$Res call({
 int stepOrder, int roleId, bool isRequired, NamedRef? role
});


$NamedRefCopyWith<$Res>? get role;

}
/// @nodoc
class _$ApprovalStepCopyWithImpl<$Res>
    implements $ApprovalStepCopyWith<$Res> {
  _$ApprovalStepCopyWithImpl(this._self, this._then);

  final ApprovalStep _self;
  final $Res Function(ApprovalStep) _then;

/// Create a copy of ApprovalStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stepOrder = null,Object? roleId = null,Object? isRequired = null,Object? role = freezed,}) {
  return _then(_self.copyWith(
stepOrder: null == stepOrder ? _self.stepOrder : stepOrder // ignore: cast_nullable_to_non_nullable
as int,roleId: null == roleId ? _self.roleId : roleId // ignore: cast_nullable_to_non_nullable
as int,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}
/// Create a copy of ApprovalStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get role {
    if (_self.role == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.role!, (value) {
    return _then(_self.copyWith(role: value));
  });
}
}


/// Adds pattern-matching-related methods to [ApprovalStep].
extension ApprovalStepPatterns on ApprovalStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApprovalStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApprovalStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApprovalStep value)  $default,){
final _that = this;
switch (_that) {
case _ApprovalStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApprovalStep value)?  $default,){
final _that = this;
switch (_that) {
case _ApprovalStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int stepOrder,  int roleId,  bool isRequired,  NamedRef? role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApprovalStep() when $default != null:
return $default(_that.stepOrder,_that.roleId,_that.isRequired,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int stepOrder,  int roleId,  bool isRequired,  NamedRef? role)  $default,) {final _that = this;
switch (_that) {
case _ApprovalStep():
return $default(_that.stepOrder,_that.roleId,_that.isRequired,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int stepOrder,  int roleId,  bool isRequired,  NamedRef? role)?  $default,) {final _that = this;
switch (_that) {
case _ApprovalStep() when $default != null:
return $default(_that.stepOrder,_that.roleId,_that.isRequired,_that.role);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApprovalStep implements ApprovalStep {
  const _ApprovalStep({required this.stepOrder, required this.roleId, this.isRequired = true, this.role});
  factory _ApprovalStep.fromJson(Map<String, dynamic> json) => _$ApprovalStepFromJson(json);

@override final  int stepOrder;
@override final  int roleId;
@override@JsonKey() final  bool isRequired;
@override final  NamedRef? role;

/// Create a copy of ApprovalStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApprovalStepCopyWith<_ApprovalStep> get copyWith => __$ApprovalStepCopyWithImpl<_ApprovalStep>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApprovalStepToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApprovalStep&&(identical(other.stepOrder, stepOrder) || other.stepOrder == stepOrder)&&(identical(other.roleId, roleId) || other.roleId == roleId)&&(identical(other.isRequired, isRequired) || other.isRequired == isRequired)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stepOrder,roleId,isRequired,role);

@override
String toString() {
  return 'ApprovalStep(stepOrder: $stepOrder, roleId: $roleId, isRequired: $isRequired, role: $role)';
}


}

/// @nodoc
abstract mixin class _$ApprovalStepCopyWith<$Res> implements $ApprovalStepCopyWith<$Res> {
  factory _$ApprovalStepCopyWith(_ApprovalStep value, $Res Function(_ApprovalStep) _then) = __$ApprovalStepCopyWithImpl;
@override @useResult
$Res call({
 int stepOrder, int roleId, bool isRequired, NamedRef? role
});


@override $NamedRefCopyWith<$Res>? get role;

}
/// @nodoc
class __$ApprovalStepCopyWithImpl<$Res>
    implements _$ApprovalStepCopyWith<$Res> {
  __$ApprovalStepCopyWithImpl(this._self, this._then);

  final _ApprovalStep _self;
  final $Res Function(_ApprovalStep) _then;

/// Create a copy of ApprovalStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stepOrder = null,Object? roleId = null,Object? isRequired = null,Object? role = freezed,}) {
  return _then(_ApprovalStep(
stepOrder: null == stepOrder ? _self.stepOrder : stepOrder // ignore: cast_nullable_to_non_nullable
as int,roleId: null == roleId ? _self.roleId : roleId // ignore: cast_nullable_to_non_nullable
as int,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as NamedRef?,
  ));
}

/// Create a copy of ApprovalStep
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NamedRefCopyWith<$Res>? get role {
    if (_self.role == null) {
    return null;
  }

  return $NamedRefCopyWith<$Res>(_self.role!, (value) {
    return _then(_self.copyWith(role: value));
  });
}
}


/// @nodoc
mixin _$ApprovalFlow {

 int get id; String get name; String get entityType;@JsonKey(fromJson: _conditionsFromJson) Map<String, dynamic> get conditions; bool get isActive; List<ApprovalStep> get steps;
/// Create a copy of ApprovalFlow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApprovalFlowCopyWith<ApprovalFlow> get copyWith => _$ApprovalFlowCopyWithImpl<ApprovalFlow>(this as ApprovalFlow, _$identity);

  /// Serializes this ApprovalFlow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApprovalFlow&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&const DeepCollectionEquality().equals(other.conditions, conditions)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.steps, steps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,entityType,const DeepCollectionEquality().hash(conditions),isActive,const DeepCollectionEquality().hash(steps));

@override
String toString() {
  return 'ApprovalFlow(id: $id, name: $name, entityType: $entityType, conditions: $conditions, isActive: $isActive, steps: $steps)';
}


}

/// @nodoc
abstract mixin class $ApprovalFlowCopyWith<$Res>  {
  factory $ApprovalFlowCopyWith(ApprovalFlow value, $Res Function(ApprovalFlow) _then) = _$ApprovalFlowCopyWithImpl;
@useResult
$Res call({
 int id, String name, String entityType,@JsonKey(fromJson: _conditionsFromJson) Map<String, dynamic> conditions, bool isActive, List<ApprovalStep> steps
});




}
/// @nodoc
class _$ApprovalFlowCopyWithImpl<$Res>
    implements $ApprovalFlowCopyWith<$Res> {
  _$ApprovalFlowCopyWithImpl(this._self, this._then);

  final ApprovalFlow _self;
  final $Res Function(ApprovalFlow) _then;

/// Create a copy of ApprovalFlow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? entityType = null,Object? conditions = null,Object? isActive = null,Object? steps = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as String,conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<ApprovalStep>,
  ));
}

}


/// Adds pattern-matching-related methods to [ApprovalFlow].
extension ApprovalFlowPatterns on ApprovalFlow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApprovalFlow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApprovalFlow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApprovalFlow value)  $default,){
final _that = this;
switch (_that) {
case _ApprovalFlow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApprovalFlow value)?  $default,){
final _that = this;
switch (_that) {
case _ApprovalFlow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String entityType, @JsonKey(fromJson: _conditionsFromJson)  Map<String, dynamic> conditions,  bool isActive,  List<ApprovalStep> steps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApprovalFlow() when $default != null:
return $default(_that.id,_that.name,_that.entityType,_that.conditions,_that.isActive,_that.steps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String entityType, @JsonKey(fromJson: _conditionsFromJson)  Map<String, dynamic> conditions,  bool isActive,  List<ApprovalStep> steps)  $default,) {final _that = this;
switch (_that) {
case _ApprovalFlow():
return $default(_that.id,_that.name,_that.entityType,_that.conditions,_that.isActive,_that.steps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String entityType, @JsonKey(fromJson: _conditionsFromJson)  Map<String, dynamic> conditions,  bool isActive,  List<ApprovalStep> steps)?  $default,) {final _that = this;
switch (_that) {
case _ApprovalFlow() when $default != null:
return $default(_that.id,_that.name,_that.entityType,_that.conditions,_that.isActive,_that.steps);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApprovalFlow extends ApprovalFlow {
  const _ApprovalFlow({required this.id, required this.name, required this.entityType, @JsonKey(fromJson: _conditionsFromJson) final  Map<String, dynamic> conditions = const <String, dynamic>{}, this.isActive = true, final  List<ApprovalStep> steps = const []}): _conditions = conditions,_steps = steps,super._();
  factory _ApprovalFlow.fromJson(Map<String, dynamic> json) => _$ApprovalFlowFromJson(json);

@override final  int id;
@override final  String name;
@override final  String entityType;
 final  Map<String, dynamic> _conditions;
@override@JsonKey(fromJson: _conditionsFromJson) Map<String, dynamic> get conditions {
  if (_conditions is EqualUnmodifiableMapView) return _conditions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_conditions);
}

@override@JsonKey() final  bool isActive;
 final  List<ApprovalStep> _steps;
@override@JsonKey() List<ApprovalStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}


/// Create a copy of ApprovalFlow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApprovalFlowCopyWith<_ApprovalFlow> get copyWith => __$ApprovalFlowCopyWithImpl<_ApprovalFlow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApprovalFlowToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApprovalFlow&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.entityType, entityType) || other.entityType == entityType)&&const DeepCollectionEquality().equals(other._conditions, _conditions)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other._steps, _steps));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,entityType,const DeepCollectionEquality().hash(_conditions),isActive,const DeepCollectionEquality().hash(_steps));

@override
String toString() {
  return 'ApprovalFlow(id: $id, name: $name, entityType: $entityType, conditions: $conditions, isActive: $isActive, steps: $steps)';
}


}

/// @nodoc
abstract mixin class _$ApprovalFlowCopyWith<$Res> implements $ApprovalFlowCopyWith<$Res> {
  factory _$ApprovalFlowCopyWith(_ApprovalFlow value, $Res Function(_ApprovalFlow) _then) = __$ApprovalFlowCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String entityType,@JsonKey(fromJson: _conditionsFromJson) Map<String, dynamic> conditions, bool isActive, List<ApprovalStep> steps
});




}
/// @nodoc
class __$ApprovalFlowCopyWithImpl<$Res>
    implements _$ApprovalFlowCopyWith<$Res> {
  __$ApprovalFlowCopyWithImpl(this._self, this._then);

  final _ApprovalFlow _self;
  final $Res Function(_ApprovalFlow) _then;

/// Create a copy of ApprovalFlow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? entityType = null,Object? conditions = null,Object? isActive = null,Object? steps = null,}) {
  return _then(_ApprovalFlow(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,entityType: null == entityType ? _self.entityType : entityType // ignore: cast_nullable_to_non_nullable
as String,conditions: null == conditions ? _self._conditions : conditions // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<ApprovalStep>,
  ));
}


}

// dart format on
