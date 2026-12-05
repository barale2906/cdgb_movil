import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_items.freezed.dart';
part 'notification_items.g.dart';

/// Lote por vencer dentro de la alerta `batch_expiring_soon`.
@freezed
abstract class ExpiringBatchItem with _$ExpiringBatchItem {
  const factory ExpiringBatchItem({
    @Default('') String productName,
    @Default('') String batchNumber,
    @Default('') String expiryDate,
    @Default(0) int daysUntilExpiry,
    @Default(0) double quantity,
    @Default('') String warehouses,
  }) = _ExpiringBatchItem;

  factory ExpiringBatchItem.fromJson(Map<String, dynamic> json) =>
      _$ExpiringBatchItemFromJson(json);
}

/// Producto en o bajo su punto de reorden (`stock_below_reorder`).
@freezed
abstract class LowStockItem with _$LowStockItem {
  const factory LowStockItem({
    @Default('') String productName,
    @Default('') String productCode,
    @Default(0) int currentStock,
    @Default(0) int reorderPoint,
    @Default('') String warehouseName,
  }) = _LowStockItem;

  factory LowStockItem.fromJson(Map<String, dynamic> json) =>
      _$LowStockItemFromJson(json);
}

/// Sensor con tendencia detectada (`condition_trend_alert`).
@freezed
abstract class SensorTrendItem with _$SensorTrendItem {
  const factory SensorTrendItem({
    @Default('') String sensorCode,
    @Default('') String direction,
    @Default('') String confidence,
  }) = _SensorTrendItem;

  factory SensorTrendItem.fromJson(Map<String, dynamic> json) =>
      _$SensorTrendItemFromJson(json);
}

/// Comprobante sin firmar dentro de la alerta `pending_signatures`.
@freezed
abstract class PendingSignatureItem with _$PendingSignatureItem {
  const factory PendingSignatureItem({
    @Default('') String documentNumber,
    @Default('') String typeLabel,
    @Default('') String warehouseName,
    @Default(0) int daysPending,
    String? createdBy,
    String? receiverName,
  }) = _PendingSignatureItem;

  factory PendingSignatureItem.fromJson(Map<String, dynamic> json) =>
      _$PendingSignatureItemFromJson(json);
}
