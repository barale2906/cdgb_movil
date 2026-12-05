// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_items.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExpiringBatchItem {

 String get productName; String get batchNumber; String get expiryDate; int get daysUntilExpiry; double get quantity; String get warehouses;
/// Create a copy of ExpiringBatchItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpiringBatchItemCopyWith<ExpiringBatchItem> get copyWith => _$ExpiringBatchItemCopyWithImpl<ExpiringBatchItem>(this as ExpiringBatchItem, _$identity);

  /// Serializes this ExpiringBatchItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpiringBatchItem&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.batchNumber, batchNumber) || other.batchNumber == batchNumber)&&(identical(other.expiryDate, expiryDate) || other.expiryDate == expiryDate)&&(identical(other.daysUntilExpiry, daysUntilExpiry) || other.daysUntilExpiry == daysUntilExpiry)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.warehouses, warehouses) || other.warehouses == warehouses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productName,batchNumber,expiryDate,daysUntilExpiry,quantity,warehouses);

@override
String toString() {
  return 'ExpiringBatchItem(productName: $productName, batchNumber: $batchNumber, expiryDate: $expiryDate, daysUntilExpiry: $daysUntilExpiry, quantity: $quantity, warehouses: $warehouses)';
}


}

/// @nodoc
abstract mixin class $ExpiringBatchItemCopyWith<$Res>  {
  factory $ExpiringBatchItemCopyWith(ExpiringBatchItem value, $Res Function(ExpiringBatchItem) _then) = _$ExpiringBatchItemCopyWithImpl;
@useResult
$Res call({
 String productName, String batchNumber, String expiryDate, int daysUntilExpiry, double quantity, String warehouses
});




}
/// @nodoc
class _$ExpiringBatchItemCopyWithImpl<$Res>
    implements $ExpiringBatchItemCopyWith<$Res> {
  _$ExpiringBatchItemCopyWithImpl(this._self, this._then);

  final ExpiringBatchItem _self;
  final $Res Function(ExpiringBatchItem) _then;

/// Create a copy of ExpiringBatchItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productName = null,Object? batchNumber = null,Object? expiryDate = null,Object? daysUntilExpiry = null,Object? quantity = null,Object? warehouses = null,}) {
  return _then(_self.copyWith(
productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,batchNumber: null == batchNumber ? _self.batchNumber : batchNumber // ignore: cast_nullable_to_non_nullable
as String,expiryDate: null == expiryDate ? _self.expiryDate : expiryDate // ignore: cast_nullable_to_non_nullable
as String,daysUntilExpiry: null == daysUntilExpiry ? _self.daysUntilExpiry : daysUntilExpiry // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,warehouses: null == warehouses ? _self.warehouses : warehouses // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpiringBatchItem].
extension ExpiringBatchItemPatterns on ExpiringBatchItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpiringBatchItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpiringBatchItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpiringBatchItem value)  $default,){
final _that = this;
switch (_that) {
case _ExpiringBatchItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpiringBatchItem value)?  $default,){
final _that = this;
switch (_that) {
case _ExpiringBatchItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productName,  String batchNumber,  String expiryDate,  int daysUntilExpiry,  double quantity,  String warehouses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpiringBatchItem() when $default != null:
return $default(_that.productName,_that.batchNumber,_that.expiryDate,_that.daysUntilExpiry,_that.quantity,_that.warehouses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productName,  String batchNumber,  String expiryDate,  int daysUntilExpiry,  double quantity,  String warehouses)  $default,) {final _that = this;
switch (_that) {
case _ExpiringBatchItem():
return $default(_that.productName,_that.batchNumber,_that.expiryDate,_that.daysUntilExpiry,_that.quantity,_that.warehouses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productName,  String batchNumber,  String expiryDate,  int daysUntilExpiry,  double quantity,  String warehouses)?  $default,) {final _that = this;
switch (_that) {
case _ExpiringBatchItem() when $default != null:
return $default(_that.productName,_that.batchNumber,_that.expiryDate,_that.daysUntilExpiry,_that.quantity,_that.warehouses);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExpiringBatchItem implements ExpiringBatchItem {
  const _ExpiringBatchItem({this.productName = '', this.batchNumber = '', this.expiryDate = '', this.daysUntilExpiry = 0, this.quantity = 0, this.warehouses = ''});
  factory _ExpiringBatchItem.fromJson(Map<String, dynamic> json) => _$ExpiringBatchItemFromJson(json);

@override@JsonKey() final  String productName;
@override@JsonKey() final  String batchNumber;
@override@JsonKey() final  String expiryDate;
@override@JsonKey() final  int daysUntilExpiry;
@override@JsonKey() final  double quantity;
@override@JsonKey() final  String warehouses;

/// Create a copy of ExpiringBatchItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpiringBatchItemCopyWith<_ExpiringBatchItem> get copyWith => __$ExpiringBatchItemCopyWithImpl<_ExpiringBatchItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpiringBatchItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpiringBatchItem&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.batchNumber, batchNumber) || other.batchNumber == batchNumber)&&(identical(other.expiryDate, expiryDate) || other.expiryDate == expiryDate)&&(identical(other.daysUntilExpiry, daysUntilExpiry) || other.daysUntilExpiry == daysUntilExpiry)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.warehouses, warehouses) || other.warehouses == warehouses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productName,batchNumber,expiryDate,daysUntilExpiry,quantity,warehouses);

@override
String toString() {
  return 'ExpiringBatchItem(productName: $productName, batchNumber: $batchNumber, expiryDate: $expiryDate, daysUntilExpiry: $daysUntilExpiry, quantity: $quantity, warehouses: $warehouses)';
}


}

/// @nodoc
abstract mixin class _$ExpiringBatchItemCopyWith<$Res> implements $ExpiringBatchItemCopyWith<$Res> {
  factory _$ExpiringBatchItemCopyWith(_ExpiringBatchItem value, $Res Function(_ExpiringBatchItem) _then) = __$ExpiringBatchItemCopyWithImpl;
@override @useResult
$Res call({
 String productName, String batchNumber, String expiryDate, int daysUntilExpiry, double quantity, String warehouses
});




}
/// @nodoc
class __$ExpiringBatchItemCopyWithImpl<$Res>
    implements _$ExpiringBatchItemCopyWith<$Res> {
  __$ExpiringBatchItemCopyWithImpl(this._self, this._then);

  final _ExpiringBatchItem _self;
  final $Res Function(_ExpiringBatchItem) _then;

/// Create a copy of ExpiringBatchItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productName = null,Object? batchNumber = null,Object? expiryDate = null,Object? daysUntilExpiry = null,Object? quantity = null,Object? warehouses = null,}) {
  return _then(_ExpiringBatchItem(
productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,batchNumber: null == batchNumber ? _self.batchNumber : batchNumber // ignore: cast_nullable_to_non_nullable
as String,expiryDate: null == expiryDate ? _self.expiryDate : expiryDate // ignore: cast_nullable_to_non_nullable
as String,daysUntilExpiry: null == daysUntilExpiry ? _self.daysUntilExpiry : daysUntilExpiry // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,warehouses: null == warehouses ? _self.warehouses : warehouses // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$LowStockItem {

 String get productName; String get productCode; int get currentStock; int get reorderPoint; String get warehouseName;
/// Create a copy of LowStockItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LowStockItemCopyWith<LowStockItem> get copyWith => _$LowStockItemCopyWithImpl<LowStockItem>(this as LowStockItem, _$identity);

  /// Serializes this LowStockItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LowStockItem&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.productCode, productCode) || other.productCode == productCode)&&(identical(other.currentStock, currentStock) || other.currentStock == currentStock)&&(identical(other.reorderPoint, reorderPoint) || other.reorderPoint == reorderPoint)&&(identical(other.warehouseName, warehouseName) || other.warehouseName == warehouseName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productName,productCode,currentStock,reorderPoint,warehouseName);

@override
String toString() {
  return 'LowStockItem(productName: $productName, productCode: $productCode, currentStock: $currentStock, reorderPoint: $reorderPoint, warehouseName: $warehouseName)';
}


}

/// @nodoc
abstract mixin class $LowStockItemCopyWith<$Res>  {
  factory $LowStockItemCopyWith(LowStockItem value, $Res Function(LowStockItem) _then) = _$LowStockItemCopyWithImpl;
@useResult
$Res call({
 String productName, String productCode, int currentStock, int reorderPoint, String warehouseName
});




}
/// @nodoc
class _$LowStockItemCopyWithImpl<$Res>
    implements $LowStockItemCopyWith<$Res> {
  _$LowStockItemCopyWithImpl(this._self, this._then);

  final LowStockItem _self;
  final $Res Function(LowStockItem) _then;

/// Create a copy of LowStockItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productName = null,Object? productCode = null,Object? currentStock = null,Object? reorderPoint = null,Object? warehouseName = null,}) {
  return _then(_self.copyWith(
productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,productCode: null == productCode ? _self.productCode : productCode // ignore: cast_nullable_to_non_nullable
as String,currentStock: null == currentStock ? _self.currentStock : currentStock // ignore: cast_nullable_to_non_nullable
as int,reorderPoint: null == reorderPoint ? _self.reorderPoint : reorderPoint // ignore: cast_nullable_to_non_nullable
as int,warehouseName: null == warehouseName ? _self.warehouseName : warehouseName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LowStockItem].
extension LowStockItemPatterns on LowStockItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LowStockItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LowStockItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LowStockItem value)  $default,){
final _that = this;
switch (_that) {
case _LowStockItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LowStockItem value)?  $default,){
final _that = this;
switch (_that) {
case _LowStockItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productName,  String productCode,  int currentStock,  int reorderPoint,  String warehouseName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LowStockItem() when $default != null:
return $default(_that.productName,_that.productCode,_that.currentStock,_that.reorderPoint,_that.warehouseName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productName,  String productCode,  int currentStock,  int reorderPoint,  String warehouseName)  $default,) {final _that = this;
switch (_that) {
case _LowStockItem():
return $default(_that.productName,_that.productCode,_that.currentStock,_that.reorderPoint,_that.warehouseName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productName,  String productCode,  int currentStock,  int reorderPoint,  String warehouseName)?  $default,) {final _that = this;
switch (_that) {
case _LowStockItem() when $default != null:
return $default(_that.productName,_that.productCode,_that.currentStock,_that.reorderPoint,_that.warehouseName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LowStockItem implements LowStockItem {
  const _LowStockItem({this.productName = '', this.productCode = '', this.currentStock = 0, this.reorderPoint = 0, this.warehouseName = ''});
  factory _LowStockItem.fromJson(Map<String, dynamic> json) => _$LowStockItemFromJson(json);

@override@JsonKey() final  String productName;
@override@JsonKey() final  String productCode;
@override@JsonKey() final  int currentStock;
@override@JsonKey() final  int reorderPoint;
@override@JsonKey() final  String warehouseName;

/// Create a copy of LowStockItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LowStockItemCopyWith<_LowStockItem> get copyWith => __$LowStockItemCopyWithImpl<_LowStockItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LowStockItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LowStockItem&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.productCode, productCode) || other.productCode == productCode)&&(identical(other.currentStock, currentStock) || other.currentStock == currentStock)&&(identical(other.reorderPoint, reorderPoint) || other.reorderPoint == reorderPoint)&&(identical(other.warehouseName, warehouseName) || other.warehouseName == warehouseName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productName,productCode,currentStock,reorderPoint,warehouseName);

@override
String toString() {
  return 'LowStockItem(productName: $productName, productCode: $productCode, currentStock: $currentStock, reorderPoint: $reorderPoint, warehouseName: $warehouseName)';
}


}

/// @nodoc
abstract mixin class _$LowStockItemCopyWith<$Res> implements $LowStockItemCopyWith<$Res> {
  factory _$LowStockItemCopyWith(_LowStockItem value, $Res Function(_LowStockItem) _then) = __$LowStockItemCopyWithImpl;
@override @useResult
$Res call({
 String productName, String productCode, int currentStock, int reorderPoint, String warehouseName
});




}
/// @nodoc
class __$LowStockItemCopyWithImpl<$Res>
    implements _$LowStockItemCopyWith<$Res> {
  __$LowStockItemCopyWithImpl(this._self, this._then);

  final _LowStockItem _self;
  final $Res Function(_LowStockItem) _then;

/// Create a copy of LowStockItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productName = null,Object? productCode = null,Object? currentStock = null,Object? reorderPoint = null,Object? warehouseName = null,}) {
  return _then(_LowStockItem(
productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,productCode: null == productCode ? _self.productCode : productCode // ignore: cast_nullable_to_non_nullable
as String,currentStock: null == currentStock ? _self.currentStock : currentStock // ignore: cast_nullable_to_non_nullable
as int,reorderPoint: null == reorderPoint ? _self.reorderPoint : reorderPoint // ignore: cast_nullable_to_non_nullable
as int,warehouseName: null == warehouseName ? _self.warehouseName : warehouseName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SensorTrendItem {

 String get sensorCode; String get direction; String get confidence;
/// Create a copy of SensorTrendItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SensorTrendItemCopyWith<SensorTrendItem> get copyWith => _$SensorTrendItemCopyWithImpl<SensorTrendItem>(this as SensorTrendItem, _$identity);

  /// Serializes this SensorTrendItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SensorTrendItem&&(identical(other.sensorCode, sensorCode) || other.sensorCode == sensorCode)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sensorCode,direction,confidence);

@override
String toString() {
  return 'SensorTrendItem(sensorCode: $sensorCode, direction: $direction, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class $SensorTrendItemCopyWith<$Res>  {
  factory $SensorTrendItemCopyWith(SensorTrendItem value, $Res Function(SensorTrendItem) _then) = _$SensorTrendItemCopyWithImpl;
@useResult
$Res call({
 String sensorCode, String direction, String confidence
});




}
/// @nodoc
class _$SensorTrendItemCopyWithImpl<$Res>
    implements $SensorTrendItemCopyWith<$Res> {
  _$SensorTrendItemCopyWithImpl(this._self, this._then);

  final SensorTrendItem _self;
  final $Res Function(SensorTrendItem) _then;

/// Create a copy of SensorTrendItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sensorCode = null,Object? direction = null,Object? confidence = null,}) {
  return _then(_self.copyWith(
sensorCode: null == sensorCode ? _self.sensorCode : sensorCode // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SensorTrendItem].
extension SensorTrendItemPatterns on SensorTrendItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SensorTrendItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SensorTrendItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SensorTrendItem value)  $default,){
final _that = this;
switch (_that) {
case _SensorTrendItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SensorTrendItem value)?  $default,){
final _that = this;
switch (_that) {
case _SensorTrendItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sensorCode,  String direction,  String confidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SensorTrendItem() when $default != null:
return $default(_that.sensorCode,_that.direction,_that.confidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sensorCode,  String direction,  String confidence)  $default,) {final _that = this;
switch (_that) {
case _SensorTrendItem():
return $default(_that.sensorCode,_that.direction,_that.confidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sensorCode,  String direction,  String confidence)?  $default,) {final _that = this;
switch (_that) {
case _SensorTrendItem() when $default != null:
return $default(_that.sensorCode,_that.direction,_that.confidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SensorTrendItem implements SensorTrendItem {
  const _SensorTrendItem({this.sensorCode = '', this.direction = '', this.confidence = ''});
  factory _SensorTrendItem.fromJson(Map<String, dynamic> json) => _$SensorTrendItemFromJson(json);

@override@JsonKey() final  String sensorCode;
@override@JsonKey() final  String direction;
@override@JsonKey() final  String confidence;

/// Create a copy of SensorTrendItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SensorTrendItemCopyWith<_SensorTrendItem> get copyWith => __$SensorTrendItemCopyWithImpl<_SensorTrendItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SensorTrendItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SensorTrendItem&&(identical(other.sensorCode, sensorCode) || other.sensorCode == sensorCode)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sensorCode,direction,confidence);

@override
String toString() {
  return 'SensorTrendItem(sensorCode: $sensorCode, direction: $direction, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class _$SensorTrendItemCopyWith<$Res> implements $SensorTrendItemCopyWith<$Res> {
  factory _$SensorTrendItemCopyWith(_SensorTrendItem value, $Res Function(_SensorTrendItem) _then) = __$SensorTrendItemCopyWithImpl;
@override @useResult
$Res call({
 String sensorCode, String direction, String confidence
});




}
/// @nodoc
class __$SensorTrendItemCopyWithImpl<$Res>
    implements _$SensorTrendItemCopyWith<$Res> {
  __$SensorTrendItemCopyWithImpl(this._self, this._then);

  final _SensorTrendItem _self;
  final $Res Function(_SensorTrendItem) _then;

/// Create a copy of SensorTrendItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sensorCode = null,Object? direction = null,Object? confidence = null,}) {
  return _then(_SensorTrendItem(
sensorCode: null == sensorCode ? _self.sensorCode : sensorCode // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PendingSignatureItem {

 String get documentNumber; String get typeLabel; String get warehouseName; int get daysPending; String? get createdBy; String? get receiverName;
/// Create a copy of PendingSignatureItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingSignatureItemCopyWith<PendingSignatureItem> get copyWith => _$PendingSignatureItemCopyWithImpl<PendingSignatureItem>(this as PendingSignatureItem, _$identity);

  /// Serializes this PendingSignatureItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingSignatureItem&&(identical(other.documentNumber, documentNumber) || other.documentNumber == documentNumber)&&(identical(other.typeLabel, typeLabel) || other.typeLabel == typeLabel)&&(identical(other.warehouseName, warehouseName) || other.warehouseName == warehouseName)&&(identical(other.daysPending, daysPending) || other.daysPending == daysPending)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.receiverName, receiverName) || other.receiverName == receiverName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,documentNumber,typeLabel,warehouseName,daysPending,createdBy,receiverName);

@override
String toString() {
  return 'PendingSignatureItem(documentNumber: $documentNumber, typeLabel: $typeLabel, warehouseName: $warehouseName, daysPending: $daysPending, createdBy: $createdBy, receiverName: $receiverName)';
}


}

/// @nodoc
abstract mixin class $PendingSignatureItemCopyWith<$Res>  {
  factory $PendingSignatureItemCopyWith(PendingSignatureItem value, $Res Function(PendingSignatureItem) _then) = _$PendingSignatureItemCopyWithImpl;
@useResult
$Res call({
 String documentNumber, String typeLabel, String warehouseName, int daysPending, String? createdBy, String? receiverName
});




}
/// @nodoc
class _$PendingSignatureItemCopyWithImpl<$Res>
    implements $PendingSignatureItemCopyWith<$Res> {
  _$PendingSignatureItemCopyWithImpl(this._self, this._then);

  final PendingSignatureItem _self;
  final $Res Function(PendingSignatureItem) _then;

/// Create a copy of PendingSignatureItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? documentNumber = null,Object? typeLabel = null,Object? warehouseName = null,Object? daysPending = null,Object? createdBy = freezed,Object? receiverName = freezed,}) {
  return _then(_self.copyWith(
documentNumber: null == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String,typeLabel: null == typeLabel ? _self.typeLabel : typeLabel // ignore: cast_nullable_to_non_nullable
as String,warehouseName: null == warehouseName ? _self.warehouseName : warehouseName // ignore: cast_nullable_to_non_nullable
as String,daysPending: null == daysPending ? _self.daysPending : daysPending // ignore: cast_nullable_to_non_nullable
as int,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,receiverName: freezed == receiverName ? _self.receiverName : receiverName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingSignatureItem].
extension PendingSignatureItemPatterns on PendingSignatureItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingSignatureItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingSignatureItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingSignatureItem value)  $default,){
final _that = this;
switch (_that) {
case _PendingSignatureItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingSignatureItem value)?  $default,){
final _that = this;
switch (_that) {
case _PendingSignatureItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String documentNumber,  String typeLabel,  String warehouseName,  int daysPending,  String? createdBy,  String? receiverName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingSignatureItem() when $default != null:
return $default(_that.documentNumber,_that.typeLabel,_that.warehouseName,_that.daysPending,_that.createdBy,_that.receiverName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String documentNumber,  String typeLabel,  String warehouseName,  int daysPending,  String? createdBy,  String? receiverName)  $default,) {final _that = this;
switch (_that) {
case _PendingSignatureItem():
return $default(_that.documentNumber,_that.typeLabel,_that.warehouseName,_that.daysPending,_that.createdBy,_that.receiverName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String documentNumber,  String typeLabel,  String warehouseName,  int daysPending,  String? createdBy,  String? receiverName)?  $default,) {final _that = this;
switch (_that) {
case _PendingSignatureItem() when $default != null:
return $default(_that.documentNumber,_that.typeLabel,_that.warehouseName,_that.daysPending,_that.createdBy,_that.receiverName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PendingSignatureItem implements PendingSignatureItem {
  const _PendingSignatureItem({this.documentNumber = '', this.typeLabel = '', this.warehouseName = '', this.daysPending = 0, this.createdBy, this.receiverName});
  factory _PendingSignatureItem.fromJson(Map<String, dynamic> json) => _$PendingSignatureItemFromJson(json);

@override@JsonKey() final  String documentNumber;
@override@JsonKey() final  String typeLabel;
@override@JsonKey() final  String warehouseName;
@override@JsonKey() final  int daysPending;
@override final  String? createdBy;
@override final  String? receiverName;

/// Create a copy of PendingSignatureItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingSignatureItemCopyWith<_PendingSignatureItem> get copyWith => __$PendingSignatureItemCopyWithImpl<_PendingSignatureItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PendingSignatureItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingSignatureItem&&(identical(other.documentNumber, documentNumber) || other.documentNumber == documentNumber)&&(identical(other.typeLabel, typeLabel) || other.typeLabel == typeLabel)&&(identical(other.warehouseName, warehouseName) || other.warehouseName == warehouseName)&&(identical(other.daysPending, daysPending) || other.daysPending == daysPending)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.receiverName, receiverName) || other.receiverName == receiverName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,documentNumber,typeLabel,warehouseName,daysPending,createdBy,receiverName);

@override
String toString() {
  return 'PendingSignatureItem(documentNumber: $documentNumber, typeLabel: $typeLabel, warehouseName: $warehouseName, daysPending: $daysPending, createdBy: $createdBy, receiverName: $receiverName)';
}


}

/// @nodoc
abstract mixin class _$PendingSignatureItemCopyWith<$Res> implements $PendingSignatureItemCopyWith<$Res> {
  factory _$PendingSignatureItemCopyWith(_PendingSignatureItem value, $Res Function(_PendingSignatureItem) _then) = __$PendingSignatureItemCopyWithImpl;
@override @useResult
$Res call({
 String documentNumber, String typeLabel, String warehouseName, int daysPending, String? createdBy, String? receiverName
});




}
/// @nodoc
class __$PendingSignatureItemCopyWithImpl<$Res>
    implements _$PendingSignatureItemCopyWith<$Res> {
  __$PendingSignatureItemCopyWithImpl(this._self, this._then);

  final _PendingSignatureItem _self;
  final $Res Function(_PendingSignatureItem) _then;

/// Create a copy of PendingSignatureItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? documentNumber = null,Object? typeLabel = null,Object? warehouseName = null,Object? daysPending = null,Object? createdBy = freezed,Object? receiverName = freezed,}) {
  return _then(_PendingSignatureItem(
documentNumber: null == documentNumber ? _self.documentNumber : documentNumber // ignore: cast_nullable_to_non_nullable
as String,typeLabel: null == typeLabel ? _self.typeLabel : typeLabel // ignore: cast_nullable_to_non_nullable
as String,warehouseName: null == warehouseName ? _self.warehouseName : warehouseName // ignore: cast_nullable_to_non_nullable
as String,daysPending: null == daysPending ? _self.daysPending : daysPending // ignore: cast_nullable_to_non_nullable
as int,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,receiverName: freezed == receiverName ? _self.receiverName : receiverName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
