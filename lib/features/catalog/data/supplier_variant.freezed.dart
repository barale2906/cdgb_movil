// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'supplier_variant.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SupplierTerms {

 String? get supplierSku; int? get productPresentationId; int get leadTimeDays;@DoubleConverter() double? get unitPrice; bool get isPreferred;
/// Create a copy of SupplierTerms
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierTermsCopyWith<SupplierTerms> get copyWith => _$SupplierTermsCopyWithImpl<SupplierTerms>(this as SupplierTerms, _$identity);

  /// Serializes this SupplierTerms to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierTerms&&(identical(other.supplierSku, supplierSku) || other.supplierSku == supplierSku)&&(identical(other.productPresentationId, productPresentationId) || other.productPresentationId == productPresentationId)&&(identical(other.leadTimeDays, leadTimeDays) || other.leadTimeDays == leadTimeDays)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.isPreferred, isPreferred) || other.isPreferred == isPreferred));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,supplierSku,productPresentationId,leadTimeDays,unitPrice,isPreferred);

@override
String toString() {
  return 'SupplierTerms(supplierSku: $supplierSku, productPresentationId: $productPresentationId, leadTimeDays: $leadTimeDays, unitPrice: $unitPrice, isPreferred: $isPreferred)';
}


}

/// @nodoc
abstract mixin class $SupplierTermsCopyWith<$Res>  {
  factory $SupplierTermsCopyWith(SupplierTerms value, $Res Function(SupplierTerms) _then) = _$SupplierTermsCopyWithImpl;
@useResult
$Res call({
 String? supplierSku, int? productPresentationId, int leadTimeDays,@DoubleConverter() double? unitPrice, bool isPreferred
});




}
/// @nodoc
class _$SupplierTermsCopyWithImpl<$Res>
    implements $SupplierTermsCopyWith<$Res> {
  _$SupplierTermsCopyWithImpl(this._self, this._then);

  final SupplierTerms _self;
  final $Res Function(SupplierTerms) _then;

/// Create a copy of SupplierTerms
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? supplierSku = freezed,Object? productPresentationId = freezed,Object? leadTimeDays = null,Object? unitPrice = freezed,Object? isPreferred = null,}) {
  return _then(_self.copyWith(
supplierSku: freezed == supplierSku ? _self.supplierSku : supplierSku // ignore: cast_nullable_to_non_nullable
as String?,productPresentationId: freezed == productPresentationId ? _self.productPresentationId : productPresentationId // ignore: cast_nullable_to_non_nullable
as int?,leadTimeDays: null == leadTimeDays ? _self.leadTimeDays : leadTimeDays // ignore: cast_nullable_to_non_nullable
as int,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double?,isPreferred: null == isPreferred ? _self.isPreferred : isPreferred // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SupplierTerms].
extension SupplierTermsPatterns on SupplierTerms {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierTerms value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierTerms() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierTerms value)  $default,){
final _that = this;
switch (_that) {
case _SupplierTerms():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierTerms value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierTerms() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? supplierSku,  int? productPresentationId,  int leadTimeDays, @DoubleConverter()  double? unitPrice,  bool isPreferred)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierTerms() when $default != null:
return $default(_that.supplierSku,_that.productPresentationId,_that.leadTimeDays,_that.unitPrice,_that.isPreferred);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? supplierSku,  int? productPresentationId,  int leadTimeDays, @DoubleConverter()  double? unitPrice,  bool isPreferred)  $default,) {final _that = this;
switch (_that) {
case _SupplierTerms():
return $default(_that.supplierSku,_that.productPresentationId,_that.leadTimeDays,_that.unitPrice,_that.isPreferred);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? supplierSku,  int? productPresentationId,  int leadTimeDays, @DoubleConverter()  double? unitPrice,  bool isPreferred)?  $default,) {final _that = this;
switch (_that) {
case _SupplierTerms() when $default != null:
return $default(_that.supplierSku,_that.productPresentationId,_that.leadTimeDays,_that.unitPrice,_that.isPreferred);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SupplierTerms implements SupplierTerms {
  const _SupplierTerms({this.supplierSku, this.productPresentationId, this.leadTimeDays = 0, @DoubleConverter() this.unitPrice, this.isPreferred = false});
  factory _SupplierTerms.fromJson(Map<String, dynamic> json) => _$SupplierTermsFromJson(json);

@override final  String? supplierSku;
@override final  int? productPresentationId;
@override@JsonKey() final  int leadTimeDays;
@override@DoubleConverter() final  double? unitPrice;
@override@JsonKey() final  bool isPreferred;

/// Create a copy of SupplierTerms
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierTermsCopyWith<_SupplierTerms> get copyWith => __$SupplierTermsCopyWithImpl<_SupplierTerms>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SupplierTermsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierTerms&&(identical(other.supplierSku, supplierSku) || other.supplierSku == supplierSku)&&(identical(other.productPresentationId, productPresentationId) || other.productPresentationId == productPresentationId)&&(identical(other.leadTimeDays, leadTimeDays) || other.leadTimeDays == leadTimeDays)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.isPreferred, isPreferred) || other.isPreferred == isPreferred));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,supplierSku,productPresentationId,leadTimeDays,unitPrice,isPreferred);

@override
String toString() {
  return 'SupplierTerms(supplierSku: $supplierSku, productPresentationId: $productPresentationId, leadTimeDays: $leadTimeDays, unitPrice: $unitPrice, isPreferred: $isPreferred)';
}


}

/// @nodoc
abstract mixin class _$SupplierTermsCopyWith<$Res> implements $SupplierTermsCopyWith<$Res> {
  factory _$SupplierTermsCopyWith(_SupplierTerms value, $Res Function(_SupplierTerms) _then) = __$SupplierTermsCopyWithImpl;
@override @useResult
$Res call({
 String? supplierSku, int? productPresentationId, int leadTimeDays,@DoubleConverter() double? unitPrice, bool isPreferred
});




}
/// @nodoc
class __$SupplierTermsCopyWithImpl<$Res>
    implements _$SupplierTermsCopyWith<$Res> {
  __$SupplierTermsCopyWithImpl(this._self, this._then);

  final _SupplierTerms _self;
  final $Res Function(_SupplierTerms) _then;

/// Create a copy of SupplierTerms
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? supplierSku = freezed,Object? productPresentationId = freezed,Object? leadTimeDays = null,Object? unitPrice = freezed,Object? isPreferred = null,}) {
  return _then(_SupplierTerms(
supplierSku: freezed == supplierSku ? _self.supplierSku : supplierSku // ignore: cast_nullable_to_non_nullable
as String?,productPresentationId: freezed == productPresentationId ? _self.productPresentationId : productPresentationId // ignore: cast_nullable_to_non_nullable
as int?,leadTimeDays: null == leadTimeDays ? _self.leadTimeDays : leadTimeDays // ignore: cast_nullable_to_non_nullable
as int,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double?,isPreferred: null == isPreferred ? _self.isPreferred : isPreferred // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SupplierVariant {

 int get id; SupplierTerms get pivot; String? get labBrand; String? get brandSku; bool get isActive; KitComponentProduct? get generic;
/// Create a copy of SupplierVariant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SupplierVariantCopyWith<SupplierVariant> get copyWith => _$SupplierVariantCopyWithImpl<SupplierVariant>(this as SupplierVariant, _$identity);

  /// Serializes this SupplierVariant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SupplierVariant&&(identical(other.id, id) || other.id == id)&&(identical(other.pivot, pivot) || other.pivot == pivot)&&(identical(other.labBrand, labBrand) || other.labBrand == labBrand)&&(identical(other.brandSku, brandSku) || other.brandSku == brandSku)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.generic, generic) || other.generic == generic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,pivot,labBrand,brandSku,isActive,generic);

@override
String toString() {
  return 'SupplierVariant(id: $id, pivot: $pivot, labBrand: $labBrand, brandSku: $brandSku, isActive: $isActive, generic: $generic)';
}


}

/// @nodoc
abstract mixin class $SupplierVariantCopyWith<$Res>  {
  factory $SupplierVariantCopyWith(SupplierVariant value, $Res Function(SupplierVariant) _then) = _$SupplierVariantCopyWithImpl;
@useResult
$Res call({
 int id, SupplierTerms pivot, String? labBrand, String? brandSku, bool isActive, KitComponentProduct? generic
});


$SupplierTermsCopyWith<$Res> get pivot;$KitComponentProductCopyWith<$Res>? get generic;

}
/// @nodoc
class _$SupplierVariantCopyWithImpl<$Res>
    implements $SupplierVariantCopyWith<$Res> {
  _$SupplierVariantCopyWithImpl(this._self, this._then);

  final SupplierVariant _self;
  final $Res Function(SupplierVariant) _then;

/// Create a copy of SupplierVariant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? pivot = null,Object? labBrand = freezed,Object? brandSku = freezed,Object? isActive = null,Object? generic = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,pivot: null == pivot ? _self.pivot : pivot // ignore: cast_nullable_to_non_nullable
as SupplierTerms,labBrand: freezed == labBrand ? _self.labBrand : labBrand // ignore: cast_nullable_to_non_nullable
as String?,brandSku: freezed == brandSku ? _self.brandSku : brandSku // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,generic: freezed == generic ? _self.generic : generic // ignore: cast_nullable_to_non_nullable
as KitComponentProduct?,
  ));
}
/// Create a copy of SupplierVariant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SupplierTermsCopyWith<$Res> get pivot {
  
  return $SupplierTermsCopyWith<$Res>(_self.pivot, (value) {
    return _then(_self.copyWith(pivot: value));
  });
}/// Create a copy of SupplierVariant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$KitComponentProductCopyWith<$Res>? get generic {
    if (_self.generic == null) {
    return null;
  }

  return $KitComponentProductCopyWith<$Res>(_self.generic!, (value) {
    return _then(_self.copyWith(generic: value));
  });
}
}


/// Adds pattern-matching-related methods to [SupplierVariant].
extension SupplierVariantPatterns on SupplierVariant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SupplierVariant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SupplierVariant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SupplierVariant value)  $default,){
final _that = this;
switch (_that) {
case _SupplierVariant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SupplierVariant value)?  $default,){
final _that = this;
switch (_that) {
case _SupplierVariant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  SupplierTerms pivot,  String? labBrand,  String? brandSku,  bool isActive,  KitComponentProduct? generic)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SupplierVariant() when $default != null:
return $default(_that.id,_that.pivot,_that.labBrand,_that.brandSku,_that.isActive,_that.generic);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  SupplierTerms pivot,  String? labBrand,  String? brandSku,  bool isActive,  KitComponentProduct? generic)  $default,) {final _that = this;
switch (_that) {
case _SupplierVariant():
return $default(_that.id,_that.pivot,_that.labBrand,_that.brandSku,_that.isActive,_that.generic);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  SupplierTerms pivot,  String? labBrand,  String? brandSku,  bool isActive,  KitComponentProduct? generic)?  $default,) {final _that = this;
switch (_that) {
case _SupplierVariant() when $default != null:
return $default(_that.id,_that.pivot,_that.labBrand,_that.brandSku,_that.isActive,_that.generic);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SupplierVariant implements SupplierVariant {
  const _SupplierVariant({required this.id, required this.pivot, this.labBrand, this.brandSku, this.isActive = true, this.generic});
  factory _SupplierVariant.fromJson(Map<String, dynamic> json) => _$SupplierVariantFromJson(json);

@override final  int id;
@override final  SupplierTerms pivot;
@override final  String? labBrand;
@override final  String? brandSku;
@override@JsonKey() final  bool isActive;
@override final  KitComponentProduct? generic;

/// Create a copy of SupplierVariant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SupplierVariantCopyWith<_SupplierVariant> get copyWith => __$SupplierVariantCopyWithImpl<_SupplierVariant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SupplierVariantToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SupplierVariant&&(identical(other.id, id) || other.id == id)&&(identical(other.pivot, pivot) || other.pivot == pivot)&&(identical(other.labBrand, labBrand) || other.labBrand == labBrand)&&(identical(other.brandSku, brandSku) || other.brandSku == brandSku)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.generic, generic) || other.generic == generic));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,pivot,labBrand,brandSku,isActive,generic);

@override
String toString() {
  return 'SupplierVariant(id: $id, pivot: $pivot, labBrand: $labBrand, brandSku: $brandSku, isActive: $isActive, generic: $generic)';
}


}

/// @nodoc
abstract mixin class _$SupplierVariantCopyWith<$Res> implements $SupplierVariantCopyWith<$Res> {
  factory _$SupplierVariantCopyWith(_SupplierVariant value, $Res Function(_SupplierVariant) _then) = __$SupplierVariantCopyWithImpl;
@override @useResult
$Res call({
 int id, SupplierTerms pivot, String? labBrand, String? brandSku, bool isActive, KitComponentProduct? generic
});


@override $SupplierTermsCopyWith<$Res> get pivot;@override $KitComponentProductCopyWith<$Res>? get generic;

}
/// @nodoc
class __$SupplierVariantCopyWithImpl<$Res>
    implements _$SupplierVariantCopyWith<$Res> {
  __$SupplierVariantCopyWithImpl(this._self, this._then);

  final _SupplierVariant _self;
  final $Res Function(_SupplierVariant) _then;

/// Create a copy of SupplierVariant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? pivot = null,Object? labBrand = freezed,Object? brandSku = freezed,Object? isActive = null,Object? generic = freezed,}) {
  return _then(_SupplierVariant(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,pivot: null == pivot ? _self.pivot : pivot // ignore: cast_nullable_to_non_nullable
as SupplierTerms,labBrand: freezed == labBrand ? _self.labBrand : labBrand // ignore: cast_nullable_to_non_nullable
as String?,brandSku: freezed == brandSku ? _self.brandSku : brandSku // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,generic: freezed == generic ? _self.generic : generic // ignore: cast_nullable_to_non_nullable
as KitComponentProduct?,
  ));
}

/// Create a copy of SupplierVariant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SupplierTermsCopyWith<$Res> get pivot {
  
  return $SupplierTermsCopyWith<$Res>(_self.pivot, (value) {
    return _then(_self.copyWith(pivot: value));
  });
}/// Create a copy of SupplierVariant
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$KitComponentProductCopyWith<$Res>? get generic {
    if (_self.generic == null) {
    return null;
  }

  return $KitComponentProductCopyWith<$Res>(_self.generic!, (value) {
    return _then(_self.copyWith(generic: value));
  });
}
}

// dart format on
