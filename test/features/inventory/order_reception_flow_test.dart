import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/text_scale.dart';

const _permissions = [
  'stock.ver',
  'almacenes.ver',
  'movimientos.entrada',
  'ordenes_compra.ver',
  'ordenes_compra.recibir',
];

const _entry = '/movements/entry';
const _receive = '/purchase-orders/12/receive';

/// Orden enviada con 15 presentaciones pendientes (línea 102).
Map<String, dynamic> _order() => Map<String, dynamic>.from(
  (fixture('purchasing/purchase_orders_response.json')['data'] as List).last
      as Map,
);

void _entryOk(FakeHttpAdapter adapter) => adapter.on(
  'POST',
  _entry,
  body: fixture('inventory/document_response.json'),
);

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness(initialPrefs: {'active_warehouse_id': 1}));

  /// Abre Inventario y desde ahí la entrada (con la orden [orderId] si se da).
  Future<void> openEntry(
    WidgetTester tester, {
    List<String> permissions = _permissions,
    int? orderId,
    List<Map<String, dynamic>>? pending,
    Map<String, dynamic>? order,
    void Function(FakeHttpAdapter adapter)? entryResponses,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 3600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final detail = order ?? _order();
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_inventory_response.json',
      )
      ..stubInventoryReads()
      ..storeSession();
    harness.adapter
      // La consulta pide primero las enviadas y luego las parciales.
      ..on('GET', '/purchase-orders', body: pagedBody(pending ?? [detail]))
      ..on('GET', '/purchase-orders', body: pagedBody([]))
      ..on('GET', '/purchase-orders/12', body: envelope(detail))
      ..on(
        'GET',
        '/warehouses/1/capacity',
        body: fixture('warehouse/capacity_response.json'),
      )
      ..on(
        'GET',
        '/cost-centers',
        body: fixture('inventory/cost_centers_response.json'),
      );
    (entryResponses ?? _entryOk)(harness.adapter);
    await harness.pump(tester);
    final context = tester.element(find.byType(NavigationBar));
    final query = orderId == null ? '' : '?order=$orderId';
    GoRouter.of(context).push('/inventory/new/entry$query').ignore();
    await AppHarness.settle(tester);
  }

  Finder dropdown(String label) => find.byWidgetPredicate(
    (w) => w is DropdownButtonFormField && w.decoration.labelText == label,
  );

  Future<void> pickOption(
    WidgetTester tester,
    String label,
    String option,
  ) async {
    await tester.tap(dropdown(label));
    await AppHarness.settle(tester, frames: 4);
    await tester.tap(find.text(option).last);
    await AppHarness.settle(tester, frames: 4);
  }

  Future<void> openOrderLine(WidgetTester tester) async {
    await tester.tap(find.textContaining('Pendiente por recibir'));
    await AppHarness.settle(tester);
  }

  /// Captura [quantity] presentaciones de la línea abierta y las agrega.
  Future<void> addOrderLine(WidgetTester tester, String quantity) async {
    await openOrderLine(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cantidad recibida'),
      quantity,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Número de lote').first,
      'L-77',
    );
    await tester.tap(
      find.widgetWithText(InputDecorator, 'Fecha de vencimiento').first,
    );
    await AppHarness.settle(tester);
    await tester.tap(find.text('ACEPTAR'));
    await AppHarness.settle(tester);
    await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
    await tester.tap(find.text('Agregar').first);
    await AppHarness.settle(tester);
  }

  Future<void> register(WidgetTester tester) async {
    await tester.tap(find.text('Registrar'));
    await AppHarness.settle(tester);
  }

  Map<String, dynamic> bodyOf(String path) =>
      harness.adapter.callsTo('POST', path).single.data as Map<String, dynamic>;

  testWidgets('elegir una orden precarga motivo, centro y productos', (
    tester,
  ) async {
    final order = _order()
      ..['cost_center'] = {'id': 77, 'name': 'Centro de la orden'};
    await openEntry(tester, order: order);

    await pickOption(
      tester,
      'Orden de compra',
      'OC-2026-0012 · Droguería Proveedor S.A.S. · Bodega Central',
    );

    expect(find.text('Recepción OC-2026-0012'), findsOneWidget);
    expect(find.text('Centro de la orden'), findsOneWidget);
    expect(find.text('Productos de la orden'), findsOneWidget);
    expect(find.textContaining('Pendiente por recibir: 15'), findsOneWidget);
  });

  testWidgets('registra la entrada y después actualiza la orden', (
    tester,
  ) async {
    await openEntry(tester, orderId: 12);
    harness.adapter.on(
      'POST',
      _receive,
      body: fixture('purchasing/purchase_order_response.json'),
    );

    await addOrderLine(tester, '10');
    await register(tester);

    final entry = bodyOf(_entry);
    final item = (entry['items'] as List).single as Map<String, dynamic>;
    expect(entry['reason'], 'Recepción OC-2026-0012');
    expect(entry['warehouse_id'], 1);
    expect(entry['cost_center_id'], 3);
    expect(item['quantity_in_presentation'], 10);
    expect(item['product_presentation_id'], isNotNull);
    expect(item['lot_number'], 'L-77');

    final line = (bodyOf(_receive)['items'] as List).single as Map;
    expect(line['item_id'], 102);
    expect(line['quantity_received'], 10);
    expect(line['location_id'], item['location_id']);
    expect(line['expiration_date'], item['expiration_date']);

    final writes = harness.adapter.requests
        .where((r) => r.method == 'POST')
        .map((r) => r.path)
        .toList();
    expect(writes, [_entry, _receive]);
    expect(
      find.textContaining('orden OC-2026-0012 actualizada'),
      findsOneWidget,
    );
  });

  testWidgets('lo agregado descuenta del pendiente y bloquea la orden', (
    tester,
  ) async {
    await openEntry(tester, orderId: 12);

    await addOrderLine(tester, '10');

    expect(find.textContaining('Pendiente por recibir: 5'), findsOneWidget);
    expect(
      find.text('Para cambiar de orden, quite los productos agregados.'),
      findsOneWidget,
    );
  });

  testWidgets('no permite recibir más de lo pendiente', (tester) async {
    await openEntry(tester, orderId: 12);

    await openOrderLine(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cantidad recibida'),
      '16',
    );
    await tester.tap(find.text('Agregar').first);
    await AppHarness.settle(tester);

    expect(
      find.text('No puede recibir más de lo que está pendiente.'),
      findsOneWidget,
    );
  });

  testWidgets('si la entrada falla la orden no se toca', (tester) async {
    await openEntry(
      tester,
      orderId: 12,
      entryResponses: (adapter) => adapter.on(
        'POST',
        _entry,
        status: 409,
        body: errorBody('La ubicación no tiene capacidad.'),
      ),
    );

    await addOrderLine(tester, '10');
    await register(tester);

    expect(find.text('La ubicación no tiene capacidad.'), findsOneWidget);
    expect(harness.adapter.callsTo('POST', _receive), isEmpty);
  });

  testWidgets('si falla la orden avisa que el stock ya entró', (tester) async {
    await openEntry(tester, orderId: 12);
    harness.adapter.on(
      'POST',
      _receive,
      status: 409,
      body: errorBody('La orden ya fue recibida.'),
    );

    await addOrderLine(tester, '10');
    await register(tester);

    expect(find.text('La orden no se actualizó'), findsOneWidget);
    expect(find.textContaining('La orden ya fue recibida.'), findsOneWidget);
    expect(find.textContaining('No repita la entrada'), findsOneWidget);
    await tester.tap(find.text('Cerrar'));
    await AppHarness.settle(tester);
    expect(find.text('Registrar'), findsNothing, reason: 'sale del formulario');
    expect(harness.adapter.callsTo('POST', _entry), hasLength(1));
    expect(harness.adapter.callsTo('POST', _receive), hasLength(1));
  });

  testWidgets('sin respuesta al registrar: se reenvía con la misma clave', (
    tester,
  ) async {
    await openEntry(
      tester,
      orderId: 12,
      entryResponses: (adapter) {
        adapter.onError('POST', _entry, DioExceptionType.receiveTimeout);
        _entryOk(adapter);
      },
    );
    harness.adapter.on(
      'POST',
      _receive,
      body: fixture('purchasing/purchase_order_response.json'),
    );

    await addOrderLine(tester, '10');
    await register(tester);

    expect(
      find.textContaining('la entrada no se duplicará'),
      findsOneWidget,
    );
    expect(harness.adapter.callsTo('POST', _receive), isEmpty);

    await register(tester);

    final keys = harness.adapter
        .callsTo('POST', _entry)
        .map((call) => call.headers['Idempotency-Key'])
        .toList();
    expect(keys, hasLength(2));
    expect(keys.first, keys.last);
    expect(harness.adapter.callsTo('POST', _receive), hasLength(1));
  });

  testWidgets('no registra una entrada sin productos', (tester) async {
    await openEntry(tester, orderId: 12);

    await register(tester);

    expect(find.text('Agregue al menos un producto.'), findsOneWidget);
    expect(harness.adapter.callsTo('POST', _entry), isEmpty);
  });

  testWidgets('con una orden exige al menos un producto de ella', (
    tester,
  ) async {
    await openEntry(tester, orderId: 12);
    harness.adapter
      ..on(
        'GET',
        '/generic-products',
        body: fixture('catalog/products_list_response.json'),
      )
      ..on(
        'GET',
        '/generic-products/5',
        body: fixture('catalog/product_detail_response.json'),
      )
      ..on(
        'GET',
        '/generic-products/5/presentations',
        body: fixture('inventory/presentations_response.json'),
      );
    await tester.enterText(find.widgetWithText(TextField, 'Producto'), 'gasa');
    await tester.pump(const Duration(milliseconds: 400));
    await AppHarness.settle(tester);
    await tester.tap(find.text('Gasa estéril 10x10'));
    await AppHarness.settle(tester);
    await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Número de lote'),
      'L-1',
    );
    await tester.tap(
      find.widgetWithText(InputDecorator, 'Fecha de vencimiento'),
    );
    await AppHarness.settle(tester);
    await tester.tap(find.text('ACEPTAR'));
    await AppHarness.settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cantidad'),
      '2',
    );
    await tester.tap(find.text('Agregar'));
    await AppHarness.settle(tester);

    await register(tester);

    expect(
      find.text('Agregue al menos un producto de la orden.'),
      findsOneWidget,
    );
    expect(harness.adapter.callsTo('POST', _entry), isEmpty);
  });

  testWidgets('una orden sin pendientes no deja registrar', (tester) async {
    final received = _order()..['status'] = 'received';
    await openEntry(tester, orderId: 12, order: received, pending: []);

    expect(
      find.text('Esta orden no tiene productos pendientes de recibir.'),
      findsOneWidget,
    );
    await register(tester);
    expect(harness.adapter.callsTo('POST', _entry), isEmpty);
  });

  testWidgets('sin órdenes pendientes lo dice', (tester) async {
    await openEntry(tester, pending: []);

    expect(
      find.text('No hay órdenes de compra pendientes por recibir.'),
      findsOneWidget,
    );
  });

  testWidgets('con texto al 200 % la recepción no se desborda', (
    tester,
  ) async {
    await openEntry(tester, orderId: 12);
    phoneWithDoubleText(tester);
    await AppHarness.settle(tester);

    await openOrderLine(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Cantidad recibida'), findsOneWidget);
  });

  testWidgets('sin permiso de recibir no ofrece vincular una orden', (
    tester,
  ) async {
    await openEntry(
      tester,
      orderId: 12,
      permissions: ['stock.ver', 'almacenes.ver', 'movimientos.entrada'],
    );

    expect(find.text('Orden de compra'), findsNothing);
    expect(harness.adapter.callsTo('GET', '/purchase-orders/12'), isEmpty);
  });
}
