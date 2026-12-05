// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_signatures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PendingSummary {

/// Pendientes de los almacenes del usuario (0 sin `stock.ver`).
 int get total;/// Con [warningDays] días o más; incluye los vencidos.
 int get warning;/// Con [overdueDays] días o más.
 int get overdue;/// Esperan la firma de recepción del usuario.
 int get assignedToMe; int get warningDays; int get overdueDays;
/// Create a copy of PendingSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingSummaryCopyWith<PendingSummary> get copyWith => _$PendingSummaryCopyWithImpl<PendingSummary>(this as PendingSummary, _$identity);

  /// Serializes this PendingSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingSummary&&(identical(other.total, total) || other.total == total)&&(identical(other.warning, warning) || other.warning == warning)&&(identical(other.overdue, overdue) || other.overdue == overdue)&&(identical(other.assignedToMe, assignedToMe) || other.assignedToMe == assignedToMe)&&(identical(other.warningDays, warningDays) || other.warningDays == warningDays)&&(identical(other.overdueDays, overdueDays) || other.overdueDays == overdueDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,total,warning,overdue,assignedToMe,warningDays,overdueDays);

@override
String toString() {
  return 'PendingSummary(total: $total, warning: $warning, overdue: $overdue, assignedToMe: $assignedToMe, warningDays: $warningDays, overdueDays: $overdueDays)';
}


}

/// @nodoc
abstract mixin class $PendingSummaryCopyWith<$Res>  {
  factory $PendingSummaryCopyWith(PendingSummary value, $Res Function(PendingSummary) _then) = _$PendingSummaryCopyWithImpl;
@useResult
$Res call({
 int total, int warning, int overdue, int assignedToMe, int warningDays, int overdueDays
});




}
/// @nodoc
class _$PendingSummaryCopyWithImpl<$Res>
    implements $PendingSummaryCopyWith<$Res> {
  _$PendingSummaryCopyWithImpl(this._self, this._then);

  final PendingSummary _self;
  final $Res Function(PendingSummary) _then;

/// Create a copy of PendingSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? warning = null,Object? overdue = null,Object? assignedToMe = null,Object? warningDays = null,Object? overdueDays = null,}) {
  return _then(_self.copyWith(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,warning: null == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as int,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as int,assignedToMe: null == assignedToMe ? _self.assignedToMe : assignedToMe // ignore: cast_nullable_to_non_nullable
as int,warningDays: null == warningDays ? _self.warningDays : warningDays // ignore: cast_nullable_to_non_nullable
as int,overdueDays: null == overdueDays ? _self.overdueDays : overdueDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingSummary].
extension PendingSummaryPatterns on PendingSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingSummary value)  $default,){
final _that = this;
switch (_that) {
case _PendingSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PendingSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  int warning,  int overdue,  int assignedToMe,  int warningDays,  int overdueDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingSummary() when $default != null:
return $default(_that.total,_that.warning,_that.overdue,_that.assignedToMe,_that.warningDays,_that.overdueDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  int warning,  int overdue,  int assignedToMe,  int warningDays,  int overdueDays)  $default,) {final _that = this;
switch (_that) {
case _PendingSummary():
return $default(_that.total,_that.warning,_that.overdue,_that.assignedToMe,_that.warningDays,_that.overdueDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  int warning,  int overdue,  int assignedToMe,  int warningDays,  int overdueDays)?  $default,) {final _that = this;
switch (_that) {
case _PendingSummary() when $default != null:
return $default(_that.total,_that.warning,_that.overdue,_that.assignedToMe,_that.warningDays,_that.overdueDays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PendingSummary extends PendingSummary {
  const _PendingSummary({this.total = 0, this.warning = 0, this.overdue = 0, this.assignedToMe = 0, this.warningDays = 20, this.overdueDays = 30}): super._();
  factory _PendingSummary.fromJson(Map<String, dynamic> json) => _$PendingSummaryFromJson(json);

/// Pendientes de los almacenes del usuario (0 sin `stock.ver`).
@override@JsonKey() final  int total;
/// Con [warningDays] días o más; incluye los vencidos.
@override@JsonKey() final  int warning;
/// Con [overdueDays] días o más.
@override@JsonKey() final  int overdue;
/// Esperan la firma de recepción del usuario.
@override@JsonKey() final  int assignedToMe;
@override@JsonKey() final  int warningDays;
@override@JsonKey() final  int overdueDays;

/// Create a copy of PendingSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingSummaryCopyWith<_PendingSummary> get copyWith => __$PendingSummaryCopyWithImpl<_PendingSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PendingSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingSummary&&(identical(other.total, total) || other.total == total)&&(identical(other.warning, warning) || other.warning == warning)&&(identical(other.overdue, overdue) || other.overdue == overdue)&&(identical(other.assignedToMe, assignedToMe) || other.assignedToMe == assignedToMe)&&(identical(other.warningDays, warningDays) || other.warningDays == warningDays)&&(identical(other.overdueDays, overdueDays) || other.overdueDays == overdueDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,total,warning,overdue,assignedToMe,warningDays,overdueDays);

@override
String toString() {
  return 'PendingSummary(total: $total, warning: $warning, overdue: $overdue, assignedToMe: $assignedToMe, warningDays: $warningDays, overdueDays: $overdueDays)';
}


}

/// @nodoc
abstract mixin class _$PendingSummaryCopyWith<$Res> implements $PendingSummaryCopyWith<$Res> {
  factory _$PendingSummaryCopyWith(_PendingSummary value, $Res Function(_PendingSummary) _then) = __$PendingSummaryCopyWithImpl;
@override @useResult
$Res call({
 int total, int warning, int overdue, int assignedToMe, int warningDays, int overdueDays
});




}
/// @nodoc
class __$PendingSummaryCopyWithImpl<$Res>
    implements _$PendingSummaryCopyWith<$Res> {
  __$PendingSummaryCopyWithImpl(this._self, this._then);

  final _PendingSummary _self;
  final $Res Function(_PendingSummary) _then;

/// Create a copy of PendingSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? warning = null,Object? overdue = null,Object? assignedToMe = null,Object? warningDays = null,Object? overdueDays = null,}) {
  return _then(_PendingSummary(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,warning: null == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as int,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as int,assignedToMe: null == assignedToMe ? _self.assignedToMe : assignedToMe // ignore: cast_nullable_to_non_nullable
as int,warningDays: null == warningDays ? _self.warningDays : warningDays // ignore: cast_nullable_to_non_nullable
as int,overdueDays: null == overdueDays ? _self.overdueDays : overdueDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
