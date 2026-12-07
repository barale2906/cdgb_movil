import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/purchasing/purchase_order.dart';

/// Recepción de órdenes de compra. La mercancía entra al inventario con una
/// entrada (`POST /movements/entry`); `receive` solo actualiza el seguimiento
/// de la orden, así que siempre se hacen las dos, en ese orden.
abstract final class OrderReception {
  static const entryPermission = 'movimientos.entrada';

  /// Permisos para vincular una orden a una entrada.
  static const orderPermissions = [
    'ordenes_compra.ver',
    'ordenes_compra.recibir',
  ];

  static const entryPath = '/inventory/new/entry';
  static const orderParameter = 'order';

  /// Entrada de inventario con la orden [orderId] ya vinculada.
  static String locationFor(int orderId) =>
      '$entryPath?$orderParameter=$orderId';
}

extension ReceivableOrder on PurchaseOrder {
  /// Líneas que aún se pueden recibir. La recepción cuenta presentaciones
  /// enteras de una variante, así que exige las dos.
  List<PurchaseOrderItem> get receivableItems => [
    if (status.canReceive)
      for (final item in items)
        if (item.productVariantId != null &&
            item.productPresentationId != null &&
            item.pendingUnits > 0)
          item,
  ];
}

extension ReceivableItem on PurchaseOrderItem {
  /// Presentaciones completas pendientes de recibir.
  int get pendingUnits => pendingQuantity.floor();
}

/// Sube con cada recepción. Quien muestra órdenes de compra la observa y se
/// recarga, sin conocer la pantalla que registra la entrada.
class PurchaseOrdersRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final purchaseOrdersRevisionProvider =
    NotifierProvider<PurchaseOrdersRevision, int>(PurchaseOrdersRevision.new);
