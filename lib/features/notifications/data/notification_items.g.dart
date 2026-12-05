// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_items.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExpiringBatchItem _$ExpiringBatchItemFromJson(Map<String, dynamic> json) =>
    _ExpiringBatchItem(
      productName: json['product_name'] as String? ?? '',
      batchNumber: json['batch_number'] as String? ?? '',
      expiryDate: json['expiry_date'] as String? ?? '',
      daysUntilExpiry: (json['days_until_expiry'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      warehouses: json['warehouses'] as String? ?? '',
    );

Map<String, dynamic> _$ExpiringBatchItemToJson(_ExpiringBatchItem instance) =>
    <String, dynamic>{
      'product_name': instance.productName,
      'batch_number': instance.batchNumber,
      'expiry_date': instance.expiryDate,
      'days_until_expiry': instance.daysUntilExpiry,
      'quantity': instance.quantity,
      'warehouses': instance.warehouses,
    };

_LowStockItem _$LowStockItemFromJson(Map<String, dynamic> json) =>
    _LowStockItem(
      productName: json['product_name'] as String? ?? '',
      productCode: json['product_code'] as String? ?? '',
      currentStock: (json['current_stock'] as num?)?.toInt() ?? 0,
      reorderPoint: (json['reorder_point'] as num?)?.toInt() ?? 0,
      warehouseName: json['warehouse_name'] as String? ?? '',
    );

Map<String, dynamic> _$LowStockItemToJson(_LowStockItem instance) =>
    <String, dynamic>{
      'product_name': instance.productName,
      'product_code': instance.productCode,
      'current_stock': instance.currentStock,
      'reorder_point': instance.reorderPoint,
      'warehouse_name': instance.warehouseName,
    };

_SensorTrendItem _$SensorTrendItemFromJson(Map<String, dynamic> json) =>
    _SensorTrendItem(
      sensorCode: json['sensor_code'] as String? ?? '',
      direction: json['direction'] as String? ?? '',
      confidence: json['confidence'] as String? ?? '',
    );

Map<String, dynamic> _$SensorTrendItemToJson(_SensorTrendItem instance) =>
    <String, dynamic>{
      'sensor_code': instance.sensorCode,
      'direction': instance.direction,
      'confidence': instance.confidence,
    };

_PendingSignatureItem _$PendingSignatureItemFromJson(
  Map<String, dynamic> json,
) => _PendingSignatureItem(
  documentNumber: json['document_number'] as String? ?? '',
  typeLabel: json['type_label'] as String? ?? '',
  warehouseName: json['warehouse_name'] as String? ?? '',
  daysPending: (json['days_pending'] as num?)?.toInt() ?? 0,
  createdBy: json['created_by'] as String?,
  receiverName: json['receiver_name'] as String?,
);

Map<String, dynamic> _$PendingSignatureItemToJson(
  _PendingSignatureItem instance,
) => <String, dynamic>{
  'document_number': instance.documentNumber,
  'type_label': instance.typeLabel,
  'warehouse_name': instance.warehouseName,
  'days_pending': instance.daysPending,
  'created_by': instance.createdBy,
  'receiver_name': instance.receiverName,
};
