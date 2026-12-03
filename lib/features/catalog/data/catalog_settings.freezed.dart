// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductCategory {

 int get id; String get name; int? get parentId; String? get code; String? get description; bool get isActive;
/// Create a copy of ProductCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCategoryCopyWith<ProductCategory> get copyWith => _$ProductCategoryCopyWithImpl<ProductCategory>(this as ProductCategory, _$identity);

  /// Serializes this ProductCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.code, code) || other.code == code)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,parentId,code,description,isActive);

@override
String toString() {
  return 'ProductCategory(id: $id, name: $name, parentId: $parentId, code: $code, description: $description, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $ProductCategoryCopyWith<$Res>  {
  factory $ProductCategoryCopyWith(ProductCategory value, $Res Function(ProductCategory) _then) = _$ProductCategoryCopyWithImpl;
@useResult
$Res call({
 int id, String name, int? parentId, String? code, String? description, bool isActive
});




}
/// @nodoc
class _$ProductCategoryCopyWithImpl<$Res>
    implements $ProductCategoryCopyWith<$Res> {
  _$ProductCategoryCopyWithImpl(this._self, this._then);

  final ProductCategory _self;
  final $Res Function(ProductCategory) _then;

/// Create a copy of ProductCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? parentId = freezed,Object? code = freezed,Object? description = freezed,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductCategory].
extension ProductCategoryPatterns on ProductCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductCategory value)  $default,){
final _that = this;
switch (_that) {
case _ProductCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductCategory value)?  $default,){
final _that = this;
switch (_that) {
case _ProductCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  int? parentId,  String? code,  String? description,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductCategory() when $default != null:
return $default(_that.id,_that.name,_that.parentId,_that.code,_that.description,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  int? parentId,  String? code,  String? description,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _ProductCategory():
return $default(_that.id,_that.name,_that.parentId,_that.code,_that.description,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  int? parentId,  String? code,  String? description,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _ProductCategory() when $default != null:
return $default(_that.id,_that.name,_that.parentId,_that.code,_that.description,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductCategory implements ProductCategory {
  const _ProductCategory({required this.id, required this.name, this.parentId, this.code, this.description, this.isActive = true});
  factory _ProductCategory.fromJson(Map<String, dynamic> json) => _$ProductCategoryFromJson(json);

@override final  int id;
@override final  String name;
@override final  int? parentId;
@override final  String? code;
@override final  String? description;
@override@JsonKey() final  bool isActive;

/// Create a copy of ProductCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCategoryCopyWith<_ProductCategory> get copyWith => __$ProductCategoryCopyWithImpl<_ProductCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.code, code) || other.code == code)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,parentId,code,description,isActive);

@override
String toString() {
  return 'ProductCategory(id: $id, name: $name, parentId: $parentId, code: $code, description: $description, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$ProductCategoryCopyWith<$Res> implements $ProductCategoryCopyWith<$Res> {
  factory _$ProductCategoryCopyWith(_ProductCategory value, $Res Function(_ProductCategory) _then) = __$ProductCategoryCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, int? parentId, String? code, String? description, bool isActive
});




}
/// @nodoc
class __$ProductCategoryCopyWithImpl<$Res>
    implements _$ProductCategoryCopyWith<$Res> {
  __$ProductCategoryCopyWithImpl(this._self, this._then);

  final _ProductCategory _self;
  final $Res Function(_ProductCategory) _then;

/// Create a copy of ProductCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? parentId = freezed,Object? code = freezed,Object? description = freezed,Object? isActive = null,}) {
  return _then(_ProductCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$UnitOfMeasure {

 int get id; String get name; String get abbreviation; bool get isBase; bool get isActive;
/// Create a copy of UnitOfMeasure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitOfMeasureCopyWith<UnitOfMeasure> get copyWith => _$UnitOfMeasureCopyWithImpl<UnitOfMeasure>(this as UnitOfMeasure, _$identity);

  /// Serializes this UnitOfMeasure to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitOfMeasure&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.abbreviation, abbreviation) || other.abbreviation == abbreviation)&&(identical(other.isBase, isBase) || other.isBase == isBase)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,abbreviation,isBase,isActive);

@override
String toString() {
  return 'UnitOfMeasure(id: $id, name: $name, abbreviation: $abbreviation, isBase: $isBase, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $UnitOfMeasureCopyWith<$Res>  {
  factory $UnitOfMeasureCopyWith(UnitOfMeasure value, $Res Function(UnitOfMeasure) _then) = _$UnitOfMeasureCopyWithImpl;
@useResult
$Res call({
 int id, String name, String abbreviation, bool isBase, bool isActive
});




}
/// @nodoc
class _$UnitOfMeasureCopyWithImpl<$Res>
    implements $UnitOfMeasureCopyWith<$Res> {
  _$UnitOfMeasureCopyWithImpl(this._self, this._then);

  final UnitOfMeasure _self;
  final $Res Function(UnitOfMeasure) _then;

/// Create a copy of UnitOfMeasure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? abbreviation = null,Object? isBase = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,abbreviation: null == abbreviation ? _self.abbreviation : abbreviation // ignore: cast_nullable_to_non_nullable
as String,isBase: null == isBase ? _self.isBase : isBase // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UnitOfMeasure].
extension UnitOfMeasurePatterns on UnitOfMeasure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnitOfMeasure value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnitOfMeasure() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnitOfMeasure value)  $default,){
final _that = this;
switch (_that) {
case _UnitOfMeasure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnitOfMeasure value)?  $default,){
final _that = this;
switch (_that) {
case _UnitOfMeasure() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String abbreviation,  bool isBase,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnitOfMeasure() when $default != null:
return $default(_that.id,_that.name,_that.abbreviation,_that.isBase,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String abbreviation,  bool isBase,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _UnitOfMeasure():
return $default(_that.id,_that.name,_that.abbreviation,_that.isBase,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String abbreviation,  bool isBase,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _UnitOfMeasure() when $default != null:
return $default(_that.id,_that.name,_that.abbreviation,_that.isBase,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UnitOfMeasure implements UnitOfMeasure {
  const _UnitOfMeasure({required this.id, required this.name, required this.abbreviation, this.isBase = false, this.isActive = true});
  factory _UnitOfMeasure.fromJson(Map<String, dynamic> json) => _$UnitOfMeasureFromJson(json);

@override final  int id;
@override final  String name;
@override final  String abbreviation;
@override@JsonKey() final  bool isBase;
@override@JsonKey() final  bool isActive;

/// Create a copy of UnitOfMeasure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnitOfMeasureCopyWith<_UnitOfMeasure> get copyWith => __$UnitOfMeasureCopyWithImpl<_UnitOfMeasure>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnitOfMeasureToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnitOfMeasure&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.abbreviation, abbreviation) || other.abbreviation == abbreviation)&&(identical(other.isBase, isBase) || other.isBase == isBase)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,abbreviation,isBase,isActive);

@override
String toString() {
  return 'UnitOfMeasure(id: $id, name: $name, abbreviation: $abbreviation, isBase: $isBase, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$UnitOfMeasureCopyWith<$Res> implements $UnitOfMeasureCopyWith<$Res> {
  factory _$UnitOfMeasureCopyWith(_UnitOfMeasure value, $Res Function(_UnitOfMeasure) _then) = __$UnitOfMeasureCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String abbreviation, bool isBase, bool isActive
});




}
/// @nodoc
class __$UnitOfMeasureCopyWithImpl<$Res>
    implements _$UnitOfMeasureCopyWith<$Res> {
  __$UnitOfMeasureCopyWithImpl(this._self, this._then);

  final _UnitOfMeasure _self;
  final $Res Function(_UnitOfMeasure) _then;

/// Create a copy of UnitOfMeasure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? abbreviation = null,Object? isBase = null,Object? isActive = null,}) {
  return _then(_UnitOfMeasure(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,abbreviation: null == abbreviation ? _self.abbreviation : abbreviation // ignore: cast_nullable_to_non_nullable
as String,isBase: null == isBase ? _self.isBase : isBase // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ProductClassification {

 int get id; String get name; String get code; String? get description; bool get hasSanitaryRegistration; bool get hasConcentration; bool get hasRiskLevel; bool get hasPharmaFields; bool get hasDeviceFields; bool get hasLabBrand;
/// Create a copy of ProductClassification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductClassificationCopyWith<ProductClassification> get copyWith => _$ProductClassificationCopyWithImpl<ProductClassification>(this as ProductClassification, _$identity);

  /// Serializes this ProductClassification to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductClassification&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.description, description) || other.description == description)&&(identical(other.hasSanitaryRegistration, hasSanitaryRegistration) || other.hasSanitaryRegistration == hasSanitaryRegistration)&&(identical(other.hasConcentration, hasConcentration) || other.hasConcentration == hasConcentration)&&(identical(other.hasRiskLevel, hasRiskLevel) || other.hasRiskLevel == hasRiskLevel)&&(identical(other.hasPharmaFields, hasPharmaFields) || other.hasPharmaFields == hasPharmaFields)&&(identical(other.hasDeviceFields, hasDeviceFields) || other.hasDeviceFields == hasDeviceFields)&&(identical(other.hasLabBrand, hasLabBrand) || other.hasLabBrand == hasLabBrand));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,code,description,hasSanitaryRegistration,hasConcentration,hasRiskLevel,hasPharmaFields,hasDeviceFields,hasLabBrand);

@override
String toString() {
  return 'ProductClassification(id: $id, name: $name, code: $code, description: $description, hasSanitaryRegistration: $hasSanitaryRegistration, hasConcentration: $hasConcentration, hasRiskLevel: $hasRiskLevel, hasPharmaFields: $hasPharmaFields, hasDeviceFields: $hasDeviceFields, hasLabBrand: $hasLabBrand)';
}


}

/// @nodoc
abstract mixin class $ProductClassificationCopyWith<$Res>  {
  factory $ProductClassificationCopyWith(ProductClassification value, $Res Function(ProductClassification) _then) = _$ProductClassificationCopyWithImpl;
@useResult
$Res call({
 int id, String name, String code, String? description, bool hasSanitaryRegistration, bool hasConcentration, bool hasRiskLevel, bool hasPharmaFields, bool hasDeviceFields, bool hasLabBrand
});




}
/// @nodoc
class _$ProductClassificationCopyWithImpl<$Res>
    implements $ProductClassificationCopyWith<$Res> {
  _$ProductClassificationCopyWithImpl(this._self, this._then);

  final ProductClassification _self;
  final $Res Function(ProductClassification) _then;

/// Create a copy of ProductClassification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = null,Object? description = freezed,Object? hasSanitaryRegistration = null,Object? hasConcentration = null,Object? hasRiskLevel = null,Object? hasPharmaFields = null,Object? hasDeviceFields = null,Object? hasLabBrand = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,hasSanitaryRegistration: null == hasSanitaryRegistration ? _self.hasSanitaryRegistration : hasSanitaryRegistration // ignore: cast_nullable_to_non_nullable
as bool,hasConcentration: null == hasConcentration ? _self.hasConcentration : hasConcentration // ignore: cast_nullable_to_non_nullable
as bool,hasRiskLevel: null == hasRiskLevel ? _self.hasRiskLevel : hasRiskLevel // ignore: cast_nullable_to_non_nullable
as bool,hasPharmaFields: null == hasPharmaFields ? _self.hasPharmaFields : hasPharmaFields // ignore: cast_nullable_to_non_nullable
as bool,hasDeviceFields: null == hasDeviceFields ? _self.hasDeviceFields : hasDeviceFields // ignore: cast_nullable_to_non_nullable
as bool,hasLabBrand: null == hasLabBrand ? _self.hasLabBrand : hasLabBrand // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductClassification].
extension ProductClassificationPatterns on ProductClassification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductClassification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductClassification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductClassification value)  $default,){
final _that = this;
switch (_that) {
case _ProductClassification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductClassification value)?  $default,){
final _that = this;
switch (_that) {
case _ProductClassification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String code,  String? description,  bool hasSanitaryRegistration,  bool hasConcentration,  bool hasRiskLevel,  bool hasPharmaFields,  bool hasDeviceFields,  bool hasLabBrand)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductClassification() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.description,_that.hasSanitaryRegistration,_that.hasConcentration,_that.hasRiskLevel,_that.hasPharmaFields,_that.hasDeviceFields,_that.hasLabBrand);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String code,  String? description,  bool hasSanitaryRegistration,  bool hasConcentration,  bool hasRiskLevel,  bool hasPharmaFields,  bool hasDeviceFields,  bool hasLabBrand)  $default,) {final _that = this;
switch (_that) {
case _ProductClassification():
return $default(_that.id,_that.name,_that.code,_that.description,_that.hasSanitaryRegistration,_that.hasConcentration,_that.hasRiskLevel,_that.hasPharmaFields,_that.hasDeviceFields,_that.hasLabBrand);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String code,  String? description,  bool hasSanitaryRegistration,  bool hasConcentration,  bool hasRiskLevel,  bool hasPharmaFields,  bool hasDeviceFields,  bool hasLabBrand)?  $default,) {final _that = this;
switch (_that) {
case _ProductClassification() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.description,_that.hasSanitaryRegistration,_that.hasConcentration,_that.hasRiskLevel,_that.hasPharmaFields,_that.hasDeviceFields,_that.hasLabBrand);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductClassification extends ProductClassification {
  const _ProductClassification({required this.id, required this.name, required this.code, this.description, this.hasSanitaryRegistration = false, this.hasConcentration = false, this.hasRiskLevel = false, this.hasPharmaFields = false, this.hasDeviceFields = false, this.hasLabBrand = false}): super._();
  factory _ProductClassification.fromJson(Map<String, dynamic> json) => _$ProductClassificationFromJson(json);

@override final  int id;
@override final  String name;
@override final  String code;
@override final  String? description;
@override@JsonKey() final  bool hasSanitaryRegistration;
@override@JsonKey() final  bool hasConcentration;
@override@JsonKey() final  bool hasRiskLevel;
@override@JsonKey() final  bool hasPharmaFields;
@override@JsonKey() final  bool hasDeviceFields;
@override@JsonKey() final  bool hasLabBrand;

/// Create a copy of ProductClassification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductClassificationCopyWith<_ProductClassification> get copyWith => __$ProductClassificationCopyWithImpl<_ProductClassification>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductClassificationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductClassification&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.description, description) || other.description == description)&&(identical(other.hasSanitaryRegistration, hasSanitaryRegistration) || other.hasSanitaryRegistration == hasSanitaryRegistration)&&(identical(other.hasConcentration, hasConcentration) || other.hasConcentration == hasConcentration)&&(identical(other.hasRiskLevel, hasRiskLevel) || other.hasRiskLevel == hasRiskLevel)&&(identical(other.hasPharmaFields, hasPharmaFields) || other.hasPharmaFields == hasPharmaFields)&&(identical(other.hasDeviceFields, hasDeviceFields) || other.hasDeviceFields == hasDeviceFields)&&(identical(other.hasLabBrand, hasLabBrand) || other.hasLabBrand == hasLabBrand));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,code,description,hasSanitaryRegistration,hasConcentration,hasRiskLevel,hasPharmaFields,hasDeviceFields,hasLabBrand);

@override
String toString() {
  return 'ProductClassification(id: $id, name: $name, code: $code, description: $description, hasSanitaryRegistration: $hasSanitaryRegistration, hasConcentration: $hasConcentration, hasRiskLevel: $hasRiskLevel, hasPharmaFields: $hasPharmaFields, hasDeviceFields: $hasDeviceFields, hasLabBrand: $hasLabBrand)';
}


}

/// @nodoc
abstract mixin class _$ProductClassificationCopyWith<$Res> implements $ProductClassificationCopyWith<$Res> {
  factory _$ProductClassificationCopyWith(_ProductClassification value, $Res Function(_ProductClassification) _then) = __$ProductClassificationCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String code, String? description, bool hasSanitaryRegistration, bool hasConcentration, bool hasRiskLevel, bool hasPharmaFields, bool hasDeviceFields, bool hasLabBrand
});




}
/// @nodoc
class __$ProductClassificationCopyWithImpl<$Res>
    implements _$ProductClassificationCopyWith<$Res> {
  __$ProductClassificationCopyWithImpl(this._self, this._then);

  final _ProductClassification _self;
  final $Res Function(_ProductClassification) _then;

/// Create a copy of ProductClassification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = null,Object? description = freezed,Object? hasSanitaryRegistration = null,Object? hasConcentration = null,Object? hasRiskLevel = null,Object? hasPharmaFields = null,Object? hasDeviceFields = null,Object? hasLabBrand = null,}) {
  return _then(_ProductClassification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,hasSanitaryRegistration: null == hasSanitaryRegistration ? _self.hasSanitaryRegistration : hasSanitaryRegistration // ignore: cast_nullable_to_non_nullable
as bool,hasConcentration: null == hasConcentration ? _self.hasConcentration : hasConcentration // ignore: cast_nullable_to_non_nullable
as bool,hasRiskLevel: null == hasRiskLevel ? _self.hasRiskLevel : hasRiskLevel // ignore: cast_nullable_to_non_nullable
as bool,hasPharmaFields: null == hasPharmaFields ? _self.hasPharmaFields : hasPharmaFields // ignore: cast_nullable_to_non_nullable
as bool,hasDeviceFields: null == hasDeviceFields ? _self.hasDeviceFields : hasDeviceFields // ignore: cast_nullable_to_non_nullable
as bool,hasLabBrand: null == hasLabBrand ? _self.hasLabBrand : hasLabBrand // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
