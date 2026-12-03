// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'control_chart.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ControlPoint {

 int get id;@DoubleConverter() double? get value; String? get recordedAt;@DoubleConverter() double? get deviation;
/// Create a copy of ControlPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlPointCopyWith<ControlPoint> get copyWith => _$ControlPointCopyWithImpl<ControlPoint>(this as ControlPoint, _$identity);

  /// Serializes this ControlPoint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlPoint&&(identical(other.id, id) || other.id == id)&&(identical(other.value, value) || other.value == value)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.deviation, deviation) || other.deviation == deviation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,value,recordedAt,deviation);

@override
String toString() {
  return 'ControlPoint(id: $id, value: $value, recordedAt: $recordedAt, deviation: $deviation)';
}


}

/// @nodoc
abstract mixin class $ControlPointCopyWith<$Res>  {
  factory $ControlPointCopyWith(ControlPoint value, $Res Function(ControlPoint) _then) = _$ControlPointCopyWithImpl;
@useResult
$Res call({
 int id,@DoubleConverter() double? value, String? recordedAt,@DoubleConverter() double? deviation
});




}
/// @nodoc
class _$ControlPointCopyWithImpl<$Res>
    implements $ControlPointCopyWith<$Res> {
  _$ControlPointCopyWithImpl(this._self, this._then);

  final ControlPoint _self;
  final $Res Function(ControlPoint) _then;

/// Create a copy of ControlPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? value = freezed,Object? recordedAt = freezed,Object? deviation = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double?,recordedAt: freezed == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as String?,deviation: freezed == deviation ? _self.deviation : deviation // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ControlPoint].
extension ControlPointPatterns on ControlPoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ControlPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ControlPoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ControlPoint value)  $default,){
final _that = this;
switch (_that) {
case _ControlPoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ControlPoint value)?  $default,){
final _that = this;
switch (_that) {
case _ControlPoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @DoubleConverter()  double? value,  String? recordedAt, @DoubleConverter()  double? deviation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ControlPoint() when $default != null:
return $default(_that.id,_that.value,_that.recordedAt,_that.deviation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @DoubleConverter()  double? value,  String? recordedAt, @DoubleConverter()  double? deviation)  $default,) {final _that = this;
switch (_that) {
case _ControlPoint():
return $default(_that.id,_that.value,_that.recordedAt,_that.deviation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @DoubleConverter()  double? value,  String? recordedAt, @DoubleConverter()  double? deviation)?  $default,) {final _that = this;
switch (_that) {
case _ControlPoint() when $default != null:
return $default(_that.id,_that.value,_that.recordedAt,_that.deviation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ControlPoint implements ControlPoint {
  const _ControlPoint({required this.id, @DoubleConverter() this.value, this.recordedAt, @DoubleConverter() this.deviation});
  factory _ControlPoint.fromJson(Map<String, dynamic> json) => _$ControlPointFromJson(json);

@override final  int id;
@override@DoubleConverter() final  double? value;
@override final  String? recordedAt;
@override@DoubleConverter() final  double? deviation;

/// Create a copy of ControlPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ControlPointCopyWith<_ControlPoint> get copyWith => __$ControlPointCopyWithImpl<_ControlPoint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ControlPointToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ControlPoint&&(identical(other.id, id) || other.id == id)&&(identical(other.value, value) || other.value == value)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.deviation, deviation) || other.deviation == deviation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,value,recordedAt,deviation);

@override
String toString() {
  return 'ControlPoint(id: $id, value: $value, recordedAt: $recordedAt, deviation: $deviation)';
}


}

/// @nodoc
abstract mixin class _$ControlPointCopyWith<$Res> implements $ControlPointCopyWith<$Res> {
  factory _$ControlPointCopyWith(_ControlPoint value, $Res Function(_ControlPoint) _then) = __$ControlPointCopyWithImpl;
@override @useResult
$Res call({
 int id,@DoubleConverter() double? value, String? recordedAt,@DoubleConverter() double? deviation
});




}
/// @nodoc
class __$ControlPointCopyWithImpl<$Res>
    implements _$ControlPointCopyWith<$Res> {
  __$ControlPointCopyWithImpl(this._self, this._then);

  final _ControlPoint _self;
  final $Res Function(_ControlPoint) _then;

/// Create a copy of ControlPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? value = freezed,Object? recordedAt = freezed,Object? deviation = freezed,}) {
  return _then(_ControlPoint(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double?,recordedAt: freezed == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as String?,deviation: freezed == deviation ? _self.deviation : deviation // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$ControlChart {

 int get totalReadings;@DoubleConverter() double? get mean;@DoubleConverter() double? get stdDev;@DoubleConverter() double? get ucl;@DoubleConverter() double? get lcl;@DoubleConverter() double? get uwl;@DoubleConverter() double? get lwl;@DoubleConverter() double? get cp;@DoubleConverter() double? get cpk; bool get processCapable; int get outOfControlCount; List<ControlPoint> get outOfControlReadings; List<ControlPoint> get readings;
/// Create a copy of ControlChart
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ControlChartCopyWith<ControlChart> get copyWith => _$ControlChartCopyWithImpl<ControlChart>(this as ControlChart, _$identity);

  /// Serializes this ControlChart to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ControlChart&&(identical(other.totalReadings, totalReadings) || other.totalReadings == totalReadings)&&(identical(other.mean, mean) || other.mean == mean)&&(identical(other.stdDev, stdDev) || other.stdDev == stdDev)&&(identical(other.ucl, ucl) || other.ucl == ucl)&&(identical(other.lcl, lcl) || other.lcl == lcl)&&(identical(other.uwl, uwl) || other.uwl == uwl)&&(identical(other.lwl, lwl) || other.lwl == lwl)&&(identical(other.cp, cp) || other.cp == cp)&&(identical(other.cpk, cpk) || other.cpk == cpk)&&(identical(other.processCapable, processCapable) || other.processCapable == processCapable)&&(identical(other.outOfControlCount, outOfControlCount) || other.outOfControlCount == outOfControlCount)&&const DeepCollectionEquality().equals(other.outOfControlReadings, outOfControlReadings)&&const DeepCollectionEquality().equals(other.readings, readings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalReadings,mean,stdDev,ucl,lcl,uwl,lwl,cp,cpk,processCapable,outOfControlCount,const DeepCollectionEquality().hash(outOfControlReadings),const DeepCollectionEquality().hash(readings));

@override
String toString() {
  return 'ControlChart(totalReadings: $totalReadings, mean: $mean, stdDev: $stdDev, ucl: $ucl, lcl: $lcl, uwl: $uwl, lwl: $lwl, cp: $cp, cpk: $cpk, processCapable: $processCapable, outOfControlCount: $outOfControlCount, outOfControlReadings: $outOfControlReadings, readings: $readings)';
}


}

/// @nodoc
abstract mixin class $ControlChartCopyWith<$Res>  {
  factory $ControlChartCopyWith(ControlChart value, $Res Function(ControlChart) _then) = _$ControlChartCopyWithImpl;
@useResult
$Res call({
 int totalReadings,@DoubleConverter() double? mean,@DoubleConverter() double? stdDev,@DoubleConverter() double? ucl,@DoubleConverter() double? lcl,@DoubleConverter() double? uwl,@DoubleConverter() double? lwl,@DoubleConverter() double? cp,@DoubleConverter() double? cpk, bool processCapable, int outOfControlCount, List<ControlPoint> outOfControlReadings, List<ControlPoint> readings
});




}
/// @nodoc
class _$ControlChartCopyWithImpl<$Res>
    implements $ControlChartCopyWith<$Res> {
  _$ControlChartCopyWithImpl(this._self, this._then);

  final ControlChart _self;
  final $Res Function(ControlChart) _then;

/// Create a copy of ControlChart
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalReadings = null,Object? mean = freezed,Object? stdDev = freezed,Object? ucl = freezed,Object? lcl = freezed,Object? uwl = freezed,Object? lwl = freezed,Object? cp = freezed,Object? cpk = freezed,Object? processCapable = null,Object? outOfControlCount = null,Object? outOfControlReadings = null,Object? readings = null,}) {
  return _then(_self.copyWith(
totalReadings: null == totalReadings ? _self.totalReadings : totalReadings // ignore: cast_nullable_to_non_nullable
as int,mean: freezed == mean ? _self.mean : mean // ignore: cast_nullable_to_non_nullable
as double?,stdDev: freezed == stdDev ? _self.stdDev : stdDev // ignore: cast_nullable_to_non_nullable
as double?,ucl: freezed == ucl ? _self.ucl : ucl // ignore: cast_nullable_to_non_nullable
as double?,lcl: freezed == lcl ? _self.lcl : lcl // ignore: cast_nullable_to_non_nullable
as double?,uwl: freezed == uwl ? _self.uwl : uwl // ignore: cast_nullable_to_non_nullable
as double?,lwl: freezed == lwl ? _self.lwl : lwl // ignore: cast_nullable_to_non_nullable
as double?,cp: freezed == cp ? _self.cp : cp // ignore: cast_nullable_to_non_nullable
as double?,cpk: freezed == cpk ? _self.cpk : cpk // ignore: cast_nullable_to_non_nullable
as double?,processCapable: null == processCapable ? _self.processCapable : processCapable // ignore: cast_nullable_to_non_nullable
as bool,outOfControlCount: null == outOfControlCount ? _self.outOfControlCount : outOfControlCount // ignore: cast_nullable_to_non_nullable
as int,outOfControlReadings: null == outOfControlReadings ? _self.outOfControlReadings : outOfControlReadings // ignore: cast_nullable_to_non_nullable
as List<ControlPoint>,readings: null == readings ? _self.readings : readings // ignore: cast_nullable_to_non_nullable
as List<ControlPoint>,
  ));
}

}


/// Adds pattern-matching-related methods to [ControlChart].
extension ControlChartPatterns on ControlChart {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ControlChart value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ControlChart() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ControlChart value)  $default,){
final _that = this;
switch (_that) {
case _ControlChart():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ControlChart value)?  $default,){
final _that = this;
switch (_that) {
case _ControlChart() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalReadings, @DoubleConverter()  double? mean, @DoubleConverter()  double? stdDev, @DoubleConverter()  double? ucl, @DoubleConverter()  double? lcl, @DoubleConverter()  double? uwl, @DoubleConverter()  double? lwl, @DoubleConverter()  double? cp, @DoubleConverter()  double? cpk,  bool processCapable,  int outOfControlCount,  List<ControlPoint> outOfControlReadings,  List<ControlPoint> readings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ControlChart() when $default != null:
return $default(_that.totalReadings,_that.mean,_that.stdDev,_that.ucl,_that.lcl,_that.uwl,_that.lwl,_that.cp,_that.cpk,_that.processCapable,_that.outOfControlCount,_that.outOfControlReadings,_that.readings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalReadings, @DoubleConverter()  double? mean, @DoubleConverter()  double? stdDev, @DoubleConverter()  double? ucl, @DoubleConverter()  double? lcl, @DoubleConverter()  double? uwl, @DoubleConverter()  double? lwl, @DoubleConverter()  double? cp, @DoubleConverter()  double? cpk,  bool processCapable,  int outOfControlCount,  List<ControlPoint> outOfControlReadings,  List<ControlPoint> readings)  $default,) {final _that = this;
switch (_that) {
case _ControlChart():
return $default(_that.totalReadings,_that.mean,_that.stdDev,_that.ucl,_that.lcl,_that.uwl,_that.lwl,_that.cp,_that.cpk,_that.processCapable,_that.outOfControlCount,_that.outOfControlReadings,_that.readings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalReadings, @DoubleConverter()  double? mean, @DoubleConverter()  double? stdDev, @DoubleConverter()  double? ucl, @DoubleConverter()  double? lcl, @DoubleConverter()  double? uwl, @DoubleConverter()  double? lwl, @DoubleConverter()  double? cp, @DoubleConverter()  double? cpk,  bool processCapable,  int outOfControlCount,  List<ControlPoint> outOfControlReadings,  List<ControlPoint> readings)?  $default,) {final _that = this;
switch (_that) {
case _ControlChart() when $default != null:
return $default(_that.totalReadings,_that.mean,_that.stdDev,_that.ucl,_that.lcl,_that.uwl,_that.lwl,_that.cp,_that.cpk,_that.processCapable,_that.outOfControlCount,_that.outOfControlReadings,_that.readings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ControlChart extends ControlChart {
  const _ControlChart({this.totalReadings = 0, @DoubleConverter() this.mean, @DoubleConverter() this.stdDev, @DoubleConverter() this.ucl, @DoubleConverter() this.lcl, @DoubleConverter() this.uwl, @DoubleConverter() this.lwl, @DoubleConverter() this.cp, @DoubleConverter() this.cpk, this.processCapable = false, this.outOfControlCount = 0, final  List<ControlPoint> outOfControlReadings = const [], final  List<ControlPoint> readings = const []}): _outOfControlReadings = outOfControlReadings,_readings = readings,super._();
  factory _ControlChart.fromJson(Map<String, dynamic> json) => _$ControlChartFromJson(json);

@override@JsonKey() final  int totalReadings;
@override@DoubleConverter() final  double? mean;
@override@DoubleConverter() final  double? stdDev;
@override@DoubleConverter() final  double? ucl;
@override@DoubleConverter() final  double? lcl;
@override@DoubleConverter() final  double? uwl;
@override@DoubleConverter() final  double? lwl;
@override@DoubleConverter() final  double? cp;
@override@DoubleConverter() final  double? cpk;
@override@JsonKey() final  bool processCapable;
@override@JsonKey() final  int outOfControlCount;
 final  List<ControlPoint> _outOfControlReadings;
@override@JsonKey() List<ControlPoint> get outOfControlReadings {
  if (_outOfControlReadings is EqualUnmodifiableListView) return _outOfControlReadings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outOfControlReadings);
}

 final  List<ControlPoint> _readings;
@override@JsonKey() List<ControlPoint> get readings {
  if (_readings is EqualUnmodifiableListView) return _readings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_readings);
}


/// Create a copy of ControlChart
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ControlChartCopyWith<_ControlChart> get copyWith => __$ControlChartCopyWithImpl<_ControlChart>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ControlChartToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ControlChart&&(identical(other.totalReadings, totalReadings) || other.totalReadings == totalReadings)&&(identical(other.mean, mean) || other.mean == mean)&&(identical(other.stdDev, stdDev) || other.stdDev == stdDev)&&(identical(other.ucl, ucl) || other.ucl == ucl)&&(identical(other.lcl, lcl) || other.lcl == lcl)&&(identical(other.uwl, uwl) || other.uwl == uwl)&&(identical(other.lwl, lwl) || other.lwl == lwl)&&(identical(other.cp, cp) || other.cp == cp)&&(identical(other.cpk, cpk) || other.cpk == cpk)&&(identical(other.processCapable, processCapable) || other.processCapable == processCapable)&&(identical(other.outOfControlCount, outOfControlCount) || other.outOfControlCount == outOfControlCount)&&const DeepCollectionEquality().equals(other._outOfControlReadings, _outOfControlReadings)&&const DeepCollectionEquality().equals(other._readings, _readings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalReadings,mean,stdDev,ucl,lcl,uwl,lwl,cp,cpk,processCapable,outOfControlCount,const DeepCollectionEquality().hash(_outOfControlReadings),const DeepCollectionEquality().hash(_readings));

@override
String toString() {
  return 'ControlChart(totalReadings: $totalReadings, mean: $mean, stdDev: $stdDev, ucl: $ucl, lcl: $lcl, uwl: $uwl, lwl: $lwl, cp: $cp, cpk: $cpk, processCapable: $processCapable, outOfControlCount: $outOfControlCount, outOfControlReadings: $outOfControlReadings, readings: $readings)';
}


}

/// @nodoc
abstract mixin class _$ControlChartCopyWith<$Res> implements $ControlChartCopyWith<$Res> {
  factory _$ControlChartCopyWith(_ControlChart value, $Res Function(_ControlChart) _then) = __$ControlChartCopyWithImpl;
@override @useResult
$Res call({
 int totalReadings,@DoubleConverter() double? mean,@DoubleConverter() double? stdDev,@DoubleConverter() double? ucl,@DoubleConverter() double? lcl,@DoubleConverter() double? uwl,@DoubleConverter() double? lwl,@DoubleConverter() double? cp,@DoubleConverter() double? cpk, bool processCapable, int outOfControlCount, List<ControlPoint> outOfControlReadings, List<ControlPoint> readings
});




}
/// @nodoc
class __$ControlChartCopyWithImpl<$Res>
    implements _$ControlChartCopyWith<$Res> {
  __$ControlChartCopyWithImpl(this._self, this._then);

  final _ControlChart _self;
  final $Res Function(_ControlChart) _then;

/// Create a copy of ControlChart
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalReadings = null,Object? mean = freezed,Object? stdDev = freezed,Object? ucl = freezed,Object? lcl = freezed,Object? uwl = freezed,Object? lwl = freezed,Object? cp = freezed,Object? cpk = freezed,Object? processCapable = null,Object? outOfControlCount = null,Object? outOfControlReadings = null,Object? readings = null,}) {
  return _then(_ControlChart(
totalReadings: null == totalReadings ? _self.totalReadings : totalReadings // ignore: cast_nullable_to_non_nullable
as int,mean: freezed == mean ? _self.mean : mean // ignore: cast_nullable_to_non_nullable
as double?,stdDev: freezed == stdDev ? _self.stdDev : stdDev // ignore: cast_nullable_to_non_nullable
as double?,ucl: freezed == ucl ? _self.ucl : ucl // ignore: cast_nullable_to_non_nullable
as double?,lcl: freezed == lcl ? _self.lcl : lcl // ignore: cast_nullable_to_non_nullable
as double?,uwl: freezed == uwl ? _self.uwl : uwl // ignore: cast_nullable_to_non_nullable
as double?,lwl: freezed == lwl ? _self.lwl : lwl // ignore: cast_nullable_to_non_nullable
as double?,cp: freezed == cp ? _self.cp : cp // ignore: cast_nullable_to_non_nullable
as double?,cpk: freezed == cpk ? _self.cpk : cpk // ignore: cast_nullable_to_non_nullable
as double?,processCapable: null == processCapable ? _self.processCapable : processCapable // ignore: cast_nullable_to_non_nullable
as bool,outOfControlCount: null == outOfControlCount ? _self.outOfControlCount : outOfControlCount // ignore: cast_nullable_to_non_nullable
as int,outOfControlReadings: null == outOfControlReadings ? _self._outOfControlReadings : outOfControlReadings // ignore: cast_nullable_to_non_nullable
as List<ControlPoint>,readings: null == readings ? _self._readings : readings // ignore: cast_nullable_to_non_nullable
as List<ControlPoint>,
  ));
}


}

// dart format on
