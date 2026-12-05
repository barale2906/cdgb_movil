// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'site.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Site {

 int get id; String get name; String? get address; bool get isActive; int get warehousesCount; int get assetsCount;/// Sitios dentro de la sede donde se ubican los activos.
 List<SitePlace> get places;
/// Create a copy of Site
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteCopyWith<Site> get copyWith => _$SiteCopyWithImpl<Site>(this as Site, _$identity);

  /// Serializes this Site to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Site&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.warehousesCount, warehousesCount) || other.warehousesCount == warehousesCount)&&(identical(other.assetsCount, assetsCount) || other.assetsCount == assetsCount)&&const DeepCollectionEquality().equals(other.places, places));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,address,isActive,warehousesCount,assetsCount,const DeepCollectionEquality().hash(places));

@override
String toString() {
  return 'Site(id: $id, name: $name, address: $address, isActive: $isActive, warehousesCount: $warehousesCount, assetsCount: $assetsCount, places: $places)';
}


}

/// @nodoc
abstract mixin class $SiteCopyWith<$Res>  {
  factory $SiteCopyWith(Site value, $Res Function(Site) _then) = _$SiteCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? address, bool isActive, int warehousesCount, int assetsCount, List<SitePlace> places
});




}
/// @nodoc
class _$SiteCopyWithImpl<$Res>
    implements $SiteCopyWith<$Res> {
  _$SiteCopyWithImpl(this._self, this._then);

  final Site _self;
  final $Res Function(Site) _then;

/// Create a copy of Site
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? address = freezed,Object? isActive = null,Object? warehousesCount = null,Object? assetsCount = null,Object? places = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,warehousesCount: null == warehousesCount ? _self.warehousesCount : warehousesCount // ignore: cast_nullable_to_non_nullable
as int,assetsCount: null == assetsCount ? _self.assetsCount : assetsCount // ignore: cast_nullable_to_non_nullable
as int,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<SitePlace>,
  ));
}

}


/// Adds pattern-matching-related methods to [Site].
extension SitePatterns on Site {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Site value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Site() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Site value)  $default,){
final _that = this;
switch (_that) {
case _Site():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Site value)?  $default,){
final _that = this;
switch (_that) {
case _Site() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? address,  bool isActive,  int warehousesCount,  int assetsCount,  List<SitePlace> places)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Site() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.isActive,_that.warehousesCount,_that.assetsCount,_that.places);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? address,  bool isActive,  int warehousesCount,  int assetsCount,  List<SitePlace> places)  $default,) {final _that = this;
switch (_that) {
case _Site():
return $default(_that.id,_that.name,_that.address,_that.isActive,_that.warehousesCount,_that.assetsCount,_that.places);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? address,  bool isActive,  int warehousesCount,  int assetsCount,  List<SitePlace> places)?  $default,) {final _that = this;
switch (_that) {
case _Site() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.isActive,_that.warehousesCount,_that.assetsCount,_that.places);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Site implements Site {
  const _Site({required this.id, required this.name, this.address, this.isActive = true, this.warehousesCount = 0, this.assetsCount = 0, final  List<SitePlace> places = const []}): _places = places;
  factory _Site.fromJson(Map<String, dynamic> json) => _$SiteFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? address;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  int warehousesCount;
@override@JsonKey() final  int assetsCount;
/// Sitios dentro de la sede donde se ubican los activos.
 final  List<SitePlace> _places;
/// Sitios dentro de la sede donde se ubican los activos.
@override@JsonKey() List<SitePlace> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}


/// Create a copy of Site
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteCopyWith<_Site> get copyWith => __$SiteCopyWithImpl<_Site>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Site&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.warehousesCount, warehousesCount) || other.warehousesCount == warehousesCount)&&(identical(other.assetsCount, assetsCount) || other.assetsCount == assetsCount)&&const DeepCollectionEquality().equals(other._places, _places));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,address,isActive,warehousesCount,assetsCount,const DeepCollectionEquality().hash(_places));

@override
String toString() {
  return 'Site(id: $id, name: $name, address: $address, isActive: $isActive, warehousesCount: $warehousesCount, assetsCount: $assetsCount, places: $places)';
}


}

/// @nodoc
abstract mixin class _$SiteCopyWith<$Res> implements $SiteCopyWith<$Res> {
  factory _$SiteCopyWith(_Site value, $Res Function(_Site) _then) = __$SiteCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? address, bool isActive, int warehousesCount, int assetsCount, List<SitePlace> places
});




}
/// @nodoc
class __$SiteCopyWithImpl<$Res>
    implements _$SiteCopyWith<$Res> {
  __$SiteCopyWithImpl(this._self, this._then);

  final _Site _self;
  final $Res Function(_Site) _then;

/// Create a copy of Site
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? address = freezed,Object? isActive = null,Object? warehousesCount = null,Object? assetsCount = null,Object? places = null,}) {
  return _then(_Site(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,warehousesCount: null == warehousesCount ? _self.warehousesCount : warehousesCount // ignore: cast_nullable_to_non_nullable
as int,assetsCount: null == assetsCount ? _self.assetsCount : assetsCount // ignore: cast_nullable_to_non_nullable
as int,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<SitePlace>,
  ));
}


}


/// @nodoc
mixin _$SitePlace {

 int get id; String get name; bool get isActive; int get assetsCount;
/// Create a copy of SitePlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SitePlaceCopyWith<SitePlace> get copyWith => _$SitePlaceCopyWithImpl<SitePlace>(this as SitePlace, _$identity);

  /// Serializes this SitePlace to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SitePlace&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.assetsCount, assetsCount) || other.assetsCount == assetsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,isActive,assetsCount);

@override
String toString() {
  return 'SitePlace(id: $id, name: $name, isActive: $isActive, assetsCount: $assetsCount)';
}


}

/// @nodoc
abstract mixin class $SitePlaceCopyWith<$Res>  {
  factory $SitePlaceCopyWith(SitePlace value, $Res Function(SitePlace) _then) = _$SitePlaceCopyWithImpl;
@useResult
$Res call({
 int id, String name, bool isActive, int assetsCount
});




}
/// @nodoc
class _$SitePlaceCopyWithImpl<$Res>
    implements $SitePlaceCopyWith<$Res> {
  _$SitePlaceCopyWithImpl(this._self, this._then);

  final SitePlace _self;
  final $Res Function(SitePlace) _then;

/// Create a copy of SitePlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? isActive = null,Object? assetsCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,assetsCount: null == assetsCount ? _self.assetsCount : assetsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SitePlace].
extension SitePlacePatterns on SitePlace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SitePlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SitePlace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SitePlace value)  $default,){
final _that = this;
switch (_that) {
case _SitePlace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SitePlace value)?  $default,){
final _that = this;
switch (_that) {
case _SitePlace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  bool isActive,  int assetsCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SitePlace() when $default != null:
return $default(_that.id,_that.name,_that.isActive,_that.assetsCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  bool isActive,  int assetsCount)  $default,) {final _that = this;
switch (_that) {
case _SitePlace():
return $default(_that.id,_that.name,_that.isActive,_that.assetsCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  bool isActive,  int assetsCount)?  $default,) {final _that = this;
switch (_that) {
case _SitePlace() when $default != null:
return $default(_that.id,_that.name,_that.isActive,_that.assetsCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SitePlace implements SitePlace {
  const _SitePlace({required this.id, required this.name, this.isActive = true, this.assetsCount = 0});
  factory _SitePlace.fromJson(Map<String, dynamic> json) => _$SitePlaceFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  int assetsCount;

/// Create a copy of SitePlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SitePlaceCopyWith<_SitePlace> get copyWith => __$SitePlaceCopyWithImpl<_SitePlace>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SitePlaceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SitePlace&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.assetsCount, assetsCount) || other.assetsCount == assetsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,isActive,assetsCount);

@override
String toString() {
  return 'SitePlace(id: $id, name: $name, isActive: $isActive, assetsCount: $assetsCount)';
}


}

/// @nodoc
abstract mixin class _$SitePlaceCopyWith<$Res> implements $SitePlaceCopyWith<$Res> {
  factory _$SitePlaceCopyWith(_SitePlace value, $Res Function(_SitePlace) _then) = __$SitePlaceCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, bool isActive, int assetsCount
});




}
/// @nodoc
class __$SitePlaceCopyWithImpl<$Res>
    implements _$SitePlaceCopyWith<$Res> {
  __$SitePlaceCopyWithImpl(this._self, this._then);

  final _SitePlace _self;
  final $Res Function(_SitePlace) _then;

/// Create a copy of SitePlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? isActive = null,Object? assetsCount = null,}) {
  return _then(_SitePlace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,assetsCount: null == assetsCount ? _self.assetsCount : assetsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
