import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/network/api_error_mapper.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/dio_client.dart';
import 'package:sga_bojanini/core/purchasing/order_reception.dart';
import 'package:sga_bojanini/core/purchasing/order_status.dart';
import 'package:sga_bojanini/core/purchasing/purchase_order.dart';

/// Lo recibido de una línea de la orden.
class PurchaseReceiveLine {
  const PurchaseReceiveLine({
    required this.itemId,
    required this.quantityReceived,
    required this.lotNumber,
    required this.expirationDate,
    required this.locationId,
  });

  final int itemId;

  /// En la presentación de la línea.
  final int quantityReceived;
  final String lotNumber;

  /// `AAAA-MM-DD`.
  final String expirationDate;
  final int locationId;

  Map<String, Object?> toJson() => {
    'item_id': itemId,
    'quantity_received': quantityReceived,
    'lot_number': lotNumber,
    'expiration_date': expirationDate,
    'location_id': locationId,
  };
}

class OrderReceptionRepository {
  const OrderReceptionRepository(this._dio);

  static const _path = '/purchase-orders';
  static const _pageSize = 100;

  final Dio _dio;

  /// Órdenes enviadas o recibidas parcialmente con algo pendiente. El mismo
  /// listado trae órdenes de gasto, que no tienen líneas de compra y quedan
  /// fuera.
  Future<List<PurchaseOrder>> pendingOrders() async {
    final pages = await Future.wait([
      _withStatus(OrderStatus.sent),
      _withStatus(OrderStatus.partiallyReceived),
    ]);
    return [
      for (final order in pages.expand((orders) => orders))
        if (order.receivableItems.isNotEmpty) order,
    ];
  }

  Future<List<PurchaseOrder>> _withStatus(OrderStatus status) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>(
          _path,
          queryParameters: {'status': status.value, 'per_page': _pageSize},
        );
        return ApiResponse.list(response, PurchaseOrder.fromJson);
      });

  Future<PurchaseOrder> order(int id) => apiCall(() async {
    final response = await _dio.get<dynamic>('$_path/$id');
    return PurchaseOrder.fromJson(ApiResponse.object(response));
  });

  /// Escritura sin idempotencia: nunca se reintenta.
  Future<void> receive(int orderId, List<PurchaseReceiveLine> lines) =>
      apiCall(() async {
        final response = await _dio.post<dynamic>(
          '$_path/$orderId/receive',
          data: {
            'items': [for (final line in lines) line.toJson()],
          },
        );
        ApiResponse.message(response);
      });
}

final orderReceptionRepositoryProvider = Provider<OrderReceptionRepository>(
  (ref) => OrderReceptionRepository(ref.watch(dioProvider)),
);

final FutureProvider<List<PurchaseOrder>> pendingReceptionProvider =
    FutureProvider.autoDispose<List<PurchaseOrder>>(
      (ref) => ref.watch(orderReceptionRepositoryProvider).pendingOrders(),
    );

final FutureProviderFamily<PurchaseOrder, int> receptionOrderProvider =
    FutureProvider.autoDispose.family<PurchaseOrder, int>(
      (ref, id) => ref.watch(orderReceptionRepositoryProvider).order(id),
    );
