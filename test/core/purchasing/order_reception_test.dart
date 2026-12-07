import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/core/purchasing/order_reception.dart';
import 'package:sga_bojanini/core/purchasing/order_reception_repository.dart';
import 'package:sga_bojanini/core/purchasing/purchase_order.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

Json _sent() => Json.from(
  (fixture('purchasing/purchase_orders_response.json')['data'] as List).last
      as Map,
);

PurchaseOrder _order(void Function(Json json) change) {
  final json = _sent();
  change(json);
  return PurchaseOrder.fromJson(json);
}

Json _item(Json order) => (order['items'] as List).single as Json;

void main() {
  group('líneas por recibir', () {
    test('una orden enviada ofrece lo pendiente en presentaciones', () {
      final order = PurchaseOrder.fromJson(_sent());

      expect(order.receivableItems.single.pendingUnits, 15);
    });

    test('una orden que no está enviada no ofrece nada', () {
      final order = _order((json) => json['status'] = 'approved');

      expect(order.receivableItems, isEmpty);
    });

    test('omite lo completo y lo que no tiene presentación', () {
      final complete = _order((json) => _item(json)['quantity_received'] = 20);
      final noPresentation = _order(
        (json) => _item(json)['product_presentation_id'] = null,
      );

      expect(complete.receivableItems, isEmpty);
      expect(noPresentation.receivableItems, isEmpty);
    });
  });

  test('la ruta de recepción lleva la orden', () {
    expect(OrderReception.locationFor(12), '/inventory/new/entry?order=12');
  });

  group('repositorio', () {
    late FakeHttpAdapter adapter;
    late OrderReceptionRepository repository;

    setUp(() async {
      adapter = FakeHttpAdapter();
      final container = ProviderContainer(
        retry: noAutoRetry,
        overrides: await baseOverrides(
          adapter: adapter,
          store: InMemoryTokenStore(),
          clock: TestClock(DateTime(2026, 12, 7)),
        ),
      );
      addTearDown(container.dispose);
      repository = container.read(orderReceptionRepositoryProvider);
    });

    test('pendientes: enviadas y parciales, sin órdenes de gasto', () async {
      final partial = _sent()
        ..['id'] = 13
        ..['status'] = 'partially_received';
      // El listado del backend mezcla órdenes de gasto, sin líneas de compra.
      final expense = _sent()
        ..['id'] = 14
        ..['items'] = <Object>[];
      adapter
        ..on('GET', '/purchase-orders', body: pagedBody([_sent(), expense]))
        ..on('GET', '/purchase-orders', body: pagedBody([partial]));

      final orders = await repository.pendingOrders();

      expect(orders.map((o) => o.id), [12, 13]);
      expect(
        adapter
            .callsTo('GET', '/purchase-orders')
            .map((call) => call.queryParameters),
        [
          {'status': 'sent', 'per_page': 100},
          {'status': 'partially_received', 'per_page': 100},
        ],
      );
    });

    test('recibir envía ítem, cantidad, lote, fecha y ubicación', () async {
      adapter.on(
        'POST',
        '/purchase-orders/12/receive',
        body: fixture('purchasing/purchase_order_response.json'),
      );

      await repository.receive(12, const [
        PurchaseReceiveLine(
          itemId: 102,
          quantityReceived: 15,
          lotNumber: 'L-77',
          expirationDate: '2027-05-01',
          locationId: 4,
        ),
      ]);

      expect(
        adapter.callsTo('POST', '/purchase-orders/12/receive').single.data,
        {
          'items': [
            {
              'item_id': 102,
              'quantity_received': 15,
              'lot_number': 'L-77',
              'expiration_date': '2027-05-01',
              'location_id': 4,
            },
          ],
        },
      );
    });

    test('un rechazo al recibir llega tipado y sin reintentos', () async {
      adapter.on(
        'POST',
        '/purchase-orders/12/receive',
        status: 409,
        body: errorBody('La orden ya fue recibida.'),
      );

      await expectLater(
        repository.receive(12, const []),
        throwsA(isA<ApiException>()),
      );
      expect(
        adapter.callsTo('POST', '/purchase-orders/12/receive'),
        hasLength(1),
      );
    });
  });
}
