// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'zone.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Zone {

 int get id; int get warehouseId; String get name; String? get code; String? get type; String? get description;@DoubleConverter() double? get tempMin;@DoubleConverter() double? get tempMax;@DoubleConverter() double? get humidityMin;@DoubleConverter() double? get humidityMax; bool get isActive;
/// Create a copy of Zone
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ZoneCopyWith<Zone> get copyWith => _$ZoneCopyWithImpl<Zone>(this as Zone, _$identity);

  /// Serializes this Zone to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Zone&&(identical(other.id, id) || other.id == id)&&(identical(other.warehouseId, warehouseId) || other.warehouseId == warehouseId)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.tempMin, tempMin) || other.tempMin == tempMin)&&(identical(other.tempMax, tempMax) || other.tempMax == tempMax)&&(identical(other.humidityMin, humidityMin) || other.humidityMin == humidityMin)&&(identical(other.humidityMax, humidityMax) || other.humidityMax == humidityMax)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,warehouseId,name,code,type,description,tempMin,tempMax,humidityMin,humidityMax,isActive);

@override
String toString() {
  return 'Zone(id: $id, warehouseId: $warehouseId, name: $name, code: $code, type: $type, description: $description, tempMin: $tempMin, tempMax: $tempMax, humidityMin: $humidityMin, humidityMax: $humidityMax, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $ZoneCopyWith<$Res>  {
  factory $ZoneCopyWith(Zone value, $Res Function(Zone) _then) = _$ZoneCopyWithImpl;
@useResult
$Res call({
 int id, int warehouseId, String name, String? code, String? type, String? description,@DoubleConverter() double? tempMin,@DoubleConverter() double? tempMax,@DoubleConverter() double? humidityMin,@DoubleConverter() double? humidityMax, bool isActive
});




}
/// @nodoc
class _$ZoneCopyWithImpl<$Res>
    implements $ZoneCopyWith<$Res> {
  _$ZoneCopyWithImpl(this._self, this._then);

  final Zone _self;
  final $Res Function(Zone) _then;

/// Create a copy of Zone
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? warehouseId = null,Object? name = null,Object? code = freezed,Object? type = freezed,Object? description = freezed,Object? tempMin = freezed,Object? tempMax = freezed,Object? humidityMin = freezed,Object? humidityMax = freezed,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,warehouseId: null == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,tempMin: freezed == tempMin ? _self.tempMin : tempMin // ignore: cast_nullable_to_non_nullable
as double?,tempMax: freezed == tempMax ? _self.tempMax : tempMax // ignore: cast_nullable_to_non_nullable
as double?,humidityMin: freezed == humidityMin ? _self.humidityMin : humidityMin // ignore: cast_nullable_to_non_nullable
as double?,humidityMax: freezed == humidityMax ? _self.humidityMax : humidityMax // ignore: cast_nullable_to_non_nullable
as double?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Zone].
extension ZonePatterns on Zone {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Zone value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Zone() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Zone value)  $default,){
final _that = this;
switch (_that) {
case _Zone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Zone value)?  $default,){
final _that = this;
switch (_that) {
case _Zone() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int warehouseId,  String name,  String? code,  String? type,  String? description, @DoubleConverter()  double? tempMin, @DoubleConverter()  double? tempMax, @DoubleConverter()  double? humidityMin, @DoubleConverter()  double? humidityMax,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Zone() when $default != null:
return $default(_that.id,_that.warehouseId,_that.name,_that.code,_that.type,_that.description,_that.tempMin,_that.tempMax,_that.humidityMin,_that.humidityMax,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int warehouseId,  String name,  String? code,  String? type,  String? description, @DoubleConverter()  double? tempMin, @DoubleConverter()  double? tempMax, @DoubleConverter()  double? humidityMin, @DoubleConverter()  double? humidityMax,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _Zone():
return $default(_that.id,_that.warehouseId,_that.name,_that.code,_that.type,_that.description,_that.tempMin,_that.tempMax,_that.humidityMin,_that.humidityMax,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int warehouseId,  String name,  String? code,  String? type,  String? description, @DoubleConverter()  double? tempMin, @DoubleConverter()  double? tempMax, @DoubleConverter()  double? humidityMin, @DoubleConverter()  double? humidityMax,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _Zone() when $default != null:
return $default(_that.id,_that.warehouseId,_that.name,_that.code,_that.type,_that.description,_that.tempMin,_that.tempMax,_that.humidityMin,_that.humidityMax,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Zone implements Zone {
  const _Zone({required this.id, required this.warehouseId, required this.name, this.code, this.type, this.description, @DoubleConverter() this.tempMin, @DoubleConverter() this.tempMax, @DoubleConverter() this.humidityMin, @DoubleConverter() this.humidityMax, this.isActive = true});
  factory _Zone.fromJson(Map<String, dynamic> json) => _$ZoneFromJson(json);

@override final  int id;
@override final  int warehouseId;
@override final  String name;
@override final  String? code;
@override final  String? type;
@override final  String? description;
@override@DoubleConverter() final  double? tempMin;
@override@DoubleConverter() final  double? tempMax;
@override@DoubleConverter() final  double? humidityMin;
@override@DoubleConverter() final  double? humidityMax;
@override@JsonKey() final  bool isActive;

/// Create a copy of Zone
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ZoneCopyWith<_Zone> get copyWith => __$ZoneCopyWithImpl<_Zone>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ZoneToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Zone&&(identical(other.id, id) || other.id == id)&&(identical(other.warehouseId, warehouseId) || other.warehouseId == warehouseId)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.tempMin, tempMin) || other.tempMin == tempMin)&&(identical(other.tempMax, tempMax) || other.tempMax == tempMax)&&(identical(other.humidityMin, humidityMin) || other.humidityMin == humidityMin)&&(identical(other.humidityMax, humidityMax) || other.humidityMax == humidityMax)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,warehouseId,name,code,type,description,tempMin,tempMax,humidityMin,humidityMax,isActive);

@override
String toString() {
  return 'Zone(id: $id, warehouseId: $warehouseId, name: $name, code: $code, type: $type, description: $description, tempMin: $tempMin, tempMax: $tempMax, humidityMin: $humidityMin, humidityMax: $humidityMax, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$ZoneCopyWith<$Res> implements $ZoneCopyWith<$Res> {
  factory _$ZoneCopyWith(_Zone value, $Res Function(_Zone) _then) = __$ZoneCopyWithImpl;
@override @useResult
$Res call({
 int id, int warehouseId, String name, String? code, String? type, String? description,@DoubleConverter() double? tempMin,@DoubleConverter() double? tempMax,@DoubleConverter() double? humidityMin,@DoubleConverter() double? humidityMax, bool isActive
});




}
/// @nodoc
class __$ZoneCopyWithImpl<$Res>
    implements _$ZoneCopyWith<$Res> {
  __$ZoneCopyWithImpl(this._self, this._then);

  final _Zone _self;
  final $Res Function(_Zone) _then;

/// Create a copy of Zone
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? warehouseId = null,Object? name = null,Object? code = freezed,Object? type = freezed,Object? description = freezed,Object? tempMin = freezed,Object? tempMax = freezed,Object? humidityMin = freezed,Object? humidityMax = freezed,Object? isActive = null,}) {
  return _then(_Zone(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,warehouseId: null == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,tempMin: freezed == tempMin ? _self.tempMin : tempMin // ignore: cast_nullable_to_non_nullable
as double?,tempMax: freezed == tempMax ? _self.tempMax : tempMax // ignore: cast_nullable_to_non_nullable
as double?,humidityMin: freezed == humidityMin ? _self.humidityMin : humidityMin // ignore: cast_nullable_to_non_nullable
as double?,humidityMax: freezed == humidityMax ? _self.humidityMax : humidityMax // ignore: cast_nullable_to_non_nullable
as double?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
