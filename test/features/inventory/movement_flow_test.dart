import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';

const _base = ['stock.ver', 'almacenes.ver', 'generic-products.ver'];

/// Lotes vigentes `(número, saldo)` en orden de vencimiento.
Map<String, dynamic> _batchesBody(List<(String, num)> lots) => {
  'success': true,
  'message': 'OK',
  'data': [
    for (final (index, lot) in lots.indexed)
      {
        'id': 100 + index,
        'product_variant_id': 50,
        'lot_number': lot.$1,
        'expiration_date': '2027-0${index + 1}-01',
        'quantity_available': lot.$2,
        'status': 'active',
      },
  ],
};

Map<String, dynamic> _productDetail(
  String productType, {
  bool withVariants = true,
}) {
  final detail = fixture('catalog/product_detail_response.json');
  final data = detail['data'] as Map<String, dynamic>;
  data['product_type'] = productType;
  if (!withVariants) data['variants'] = <Object>[];
  return detail;
}

/// Almacén recién creado: sin zonas ni ubicaciones.
Map<String, dynamic> _capacityWithoutLocations() {
  final capacity = fixture('warehouse/capacity_response.json');
  (capacity['data'] as Map<String, dynamic>)['zones'] = <Object>[];
  return capacity;
}

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness(initialPrefs: {'active_warehouse_id': 1}));

  Future<void> open(
    WidgetTester tester,
    List<String> permissions,
    String typeLabel, {
    String productType = 'kit',
    bool withVariants = true,
    Map<String, dynamic>? batches,
    Map<String, dynamic>? capacity,
    Map<String, dynamic>? products,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 2600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    harness
      ..stubSignedInUser(
        permissions: [..._base, ...permissions],
        menu: 'auth/menu_inventory_response.json',
      )
      ..stubInventoryReads()
      ..storeSession();
    harness.adapter
      ..on(
        'GET',
        '/generic-products',
        body: products ?? fixture('catalog/products_list_response.json'),
      )
      ..on(
        'GET',
        '/generic-products/5',
        body: _productDetail(productType, withVariants: withVariants),
      )
      ..on(
        'GET',
        '/generic-products/5/kit-availability',
        body: {
          'success': true,
          'message': 'OK',
          'data': {'available_kits': 7},
        },
      )
      ..on(
        'GET',
        '/generic-products/5/presentations',
        body: fixture('inventory/presentations_response.json'),
      )
      ..on(
        'GET',
        '/generic-products/5/batches',
        body: batches ?? fixture('inventory/batches_response.json'),
      )
      ..on(
        'GET',
        '/warehouses/1/capacity',
        body: capacity ?? fixture('warehouse/capacity_response.json'),
      )
      ..on(
        'GET',
        '/cost-centers',
        body: fixture('inventory/cost_centers_response.json'),
      );
    await harness.pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Inventario'),
      ),
    );
    await AppHarness.settle(tester);
    await tester.tap(find.text('Nuevo movimiento'));
    await AppHarness.settle(tester);
    await tester.tap(find.text(typeLabel));
    await AppHarness.settle(tester);
  }

  Future<void> pickProduct(WidgetTester tester) async {
    // El buscador es un campo del formulario: se escribe y se elige la
    // coincidencia que aparece debajo.
    await tester.enterText(find.widgetWithText(TextField, 'Producto'), 'gasa');
    await tester.pump(const Duration(milliseconds: 400));
    await AppHarness.settle(tester);
    // La tarjeta de una línea ya agregada también es un ListTile (sin toque).
    await tester.tap(
      find.ancestor(
        of: find.text('Gasa estéril 10x10'),
        matching: find.byWidgetPredicate(
          (w) => w is ListTile && w.onTap != null,
        ),
      ),
    );
    await AppHarness.settle(tester);
  }

  Future<void> pickOption(
    WidgetTester tester,
    String label,
    String option,
  ) async {
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is DropdownButtonFormField && w.decoration.labelText == label,
      ),
    );
    await AppHarness.settle(tester, frames: 4);
    await tester.tap(find.text(option).last);
    await AppHarness.settle(tester, frames: 4);
  }

  Future<void> typeInto(WidgetTester tester, String label, String text) async {
    await tester.enterText(find.widgetWithText(TextFormField, label), text);
    await tester.pump();
  }

  group('entrada', () {
    Future<void> fillItem(WidgetTester tester) async {
      await pickProduct(tester);
      await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
      await typeInto(tester, 'Número de lote', 'L-NUEVO');
      await tester.tap(find.widgetWithText(DateField, 'Fecha de vencimiento'));
      await AppHarness.settle(tester);
      await tester.tap(find.text('ACEPTAR'));
      await AppHarness.settle(tester);
      await typeInto(tester, 'Cantidad', '12,5');
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);
    }

    testWidgets('registra una entrada con lote, ubicación y cantidad', (
      tester,
    ) async {
      await open(tester, ['movimientos.entrada'], 'Entrada');
      harness.adapter.on(
        'POST',
        '/movements/entry',
        status: 201,
        body: fixture('inventory/document_response.json'),
      );

      await fillItem(tester);
      expect(find.text('Gasa estéril 10x10'), findsWidgets);
      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      final body =
          harness.adapter.callsTo('POST', '/movements/entry').single.data
              as Map;
      expect(body['warehouse_id'], 1);
      final item = (body['items'] as List).single as Map;
      expect(item['product_variant_id'], 50);
      expect(item['location_id'], 100);
      expect(item['lot_number'], 'L-NUEVO');
      expect(item['quantity_base'], 12.5);
      expect(item.containsKey('product_presentation_id'), isFalse);
      expect(
        find.textContaining('Comprobante SAL-2026-000123 registrado'),
        findsOneWidget,
      );
    });

    testWidgets('sin productos no envía y lo indica', (tester) async {
      await open(tester, ['movimientos.entrada'], 'Entrada');

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      expect(find.text('Agregue al menos un producto.'), findsOneWidget);
      expect(harness.adapter.callsTo('POST', '/movements/entry'), isEmpty);
    });

    testWidgets('la hoja valida los campos obligatorios', (tester) async {
      await open(tester, ['movimientos.entrada'], 'Entrada');
      await pickProduct(tester);

      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);

      expect(find.text('Este campo es obligatorio.'), findsWidgets);
      expect(find.text('Ingrese un número válido.'), findsOneWidget);
    });

    testWidgets('el buscador es un campo del formulario, sin botón', (
      tester,
    ) async {
      await open(tester, ['movimientos.entrada'], 'Entrada');

      expect(find.widgetWithText(TextField, 'Producto'), findsOneWidget);
      expect(find.text('Agregar producto'), findsNothing);
      expect(find.text('Cantidad'), findsNothing, reason: 'aún sin producto');
      expect(find.text('Gasa estéril 10x10'), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextField, 'Producto'),
        'gasa',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await AppHarness.settle(tester);
      expect(
        find.widgetWithText(ListTile, 'Gasa estéril 10x10'),
        findsOneWidget,
        reason: 'las coincidencias aparecen al escribir',
      );
      expect(find.text('Cantidad'), findsNothing);

      await tester.tap(find.widgetWithText(ListTile, 'Gasa estéril 10x10'));
      await AppHarness.settle(tester);

      expect(find.widgetWithText(ListTile, 'Gasa estéril 10x10'), findsNothing);
      expect(find.text('Cantidad'), findsOneWidget);
    });

    testWidgets('sin coincidencias lo avisa', (tester) async {
      await open(
        tester,
        ['movimientos.entrada'],
        'Entrada',
        products: {'success': true, 'message': 'OK', 'data': <Object>[]},
      );

      await tester.enterText(
        find.widgetWithText(TextField, 'Producto'),
        'zzz',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await AppHarness.settle(tester);

      expect(find.text('No se encontraron productos.'), findsOneWidget);
    });

    testWidgets('borrar el producto elegido vuelve a mostrar el buscador', (
      tester,
    ) async {
      await open(tester, ['movimientos.entrada'], 'Entrada');
      await pickProduct(tester);

      await tester.tap(find.byTooltip('Borrar búsqueda'));
      await AppHarness.settle(tester);

      expect(find.text('Cantidad'), findsNothing);
      expect(find.widgetWithText(TextField, 'Producto'), findsOneWidget);
    });

    testWidgets('con presentación envía la cantidad en la presentación', (
      tester,
    ) async {
      await open(tester, ['movimientos.entrada'], 'Entrada');
      harness.adapter.on(
        'POST',
        '/movements/entry',
        status: 201,
        body: fixture('inventory/document_response.json'),
      );
      await pickProduct(tester);
      await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
      await typeInto(tester, 'Número de lote', 'L-P');
      await tester.tap(find.widgetWithText(DateField, 'Fecha de vencimiento'));
      await AppHarness.settle(tester);
      await tester.tap(find.text('ACEPTAR'));
      await AppHarness.settle(tester);
      await pickOption(tester, 'Presentación', 'Caja x 100');
      await typeInto(tester, 'Cantidad', '2');
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      final item =
          ((harness.adapter.callsTo('POST', '/movements/entry').single.data
                          as Map)['items']
                      as List)
                  .single
              as Map;
      expect(item['product_presentation_id'], 3);
      expect(item['quantity_in_presentation'], 2.0);
      expect(item.containsKey('quantity_base'), isFalse);
    });

    testWidgets('timeout: advierte revisar el historial y no reintenta', (
      tester,
    ) async {
      await open(tester, ['movimientos.entrada'], 'Entrada');
      harness.adapter.onError(
        'POST',
        '/movements/entry',
        DioExceptionType.receiveTimeout,
      );
      await fillItem(tester);

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      expect(
        find.textContaining('Antes de repetirlo, revise el historial'),
        findsOneWidget,
      );
      expect(harness.adapter.callsTo('POST', '/movements/entry'), hasLength(1));
    });
  });

  group('salida', () {
    testWidgets('sin centros_costo.ver explica por qué no se puede', (
      tester,
    ) async {
      await open(tester, ['movimientos.salida'], 'Salida');
      expect(
        find.text(
          'Para registrar salidas se necesita poder consultar centros de '
          'costo.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('registra la salida con FEFO y abre el comprobante pendiente', (
      tester,
    ) async {
      await open(tester, ['movimientos.salida', 'centros_costo.ver'], 'Salida');
      harness.adapter.on(
        'POST',
        '/movements/exit',
        status: 201,
        body: fixture('inventory/document_response.json'),
      );

      await pickOption(tester, 'Centro de costo', 'URG · Urgencias');
      await pickProduct(tester);
      await typeInto(tester, 'Cantidad', '3');
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);
      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      final body =
          harness.adapter.callsTo('POST', '/movements/exit').single.data as Map;
      expect(body['cost_center_id'], 4);
      expect((body['items'] as List).single, {
        'generic_product_id': 5,
        'quantity': 3.0,
      });
      expect(
        find.text('PENDIENTE DE FIRMA'),
        findsOneWidget,
        reason: 'abre el detalle pendiente',
      );
      expect(find.text('SAL-2026-000123'), findsWidgets);
    });

    Future<void> addQuantity(WidgetTester tester, String quantity) async {
      await pickProduct(tester);
      await typeInto(tester, 'Cantidad', quantity);
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);
    }

    testWidgets('no deja agregar más unidades que el saldo de los lotes', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.salida', 'centros_costo.ver'],
        'Salida',
        productType: 'simple',
      );

      await addQuantity(tester, '41');
      expect(
        find.text('La cantidad supera el stock disponible (40).'),
        findsOneWidget,
      );

      await typeInto(tester, 'Cantidad', '40');
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);
      expect(find.textContaining('supera el stock'), findsNothing);
      expect(find.text('Gasa estéril 10x10'), findsOneWidget);
    });

    testWidgets('muestra las unidades disponibles de cada lote vigente', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.salida', 'centros_costo.ver'],
        'Salida',
        productType: 'simple',
      );
      await pickProduct(tester);

      expect(find.text('Disponible por lote'), findsOneWidget);
      expect(find.text('Total: 40 und'), findsOneWidget);
      expect(find.text('L-2026-01'), findsOneWidget);
      expect(find.text('40 und'), findsOneWidget);
      expect(find.text('L-2025-09'), findsNothing, reason: 'lote vencido');
    });

    testWidgets('en un kit el límite son los kits que se pueden armar', (
      tester,
    ) async {
      await open(tester, ['movimientos.salida', 'centros_costo.ver'], 'Salida');

      await addQuantity(tester, '8');

      expect(
        find.text('La cantidad supera el stock disponible (7).'),
        findsOneWidget,
      );
    });

    testWidgets('unifica el mismo producto y valida la suma acumulada', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.salida', 'centros_costo.ver'],
        'Salida',
        productType: 'simple',
      );
      await addQuantity(tester, '30');

      await addQuantity(tester, '11');
      expect(
        find.text('Ya agregó 30 de este producto; solo quedan 10 disponibles.'),
        findsOneWidget,
      );

      await typeInto(tester, 'Cantidad', '10');
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);

      expect(find.text('Gasa estéril 10x10'), findsOneWidget);
      expect(
        find.text('40 · L-2026-01'),
        findsOneWidget,
        reason: 'una sola línea del mismo lote: 30 + 10',
      );
    });

    testWidgets('sin lote elegido reparte entre lotes y muestra de cuál sale', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.salida', 'centros_costo.ver'],
        'Salida',
        productType: 'simple',
        batches: _batchesBody([('L-A', 10), ('L-B', 12)]),
      );

      await addQuantity(tester, '15');
      expect(find.text('10 · L-A'), findsOneWidget);
      expect(find.text('5 · L-B'), findsOneWidget);

      await addQuantity(tester, '7');
      expect(find.text('10 · L-A'), findsOneWidget);
      expect(
        find.text('12 · L-B'),
        findsOneWidget,
        reason: 'mismo lote: 5 + 7',
      );

      await addQuantity(tester, '1');
      expect(
        find.text('Ya agregó 22 de este producto; solo quedan 0 disponibles.'),
        findsOneWidget,
      );
    });

    testWidgets('envía el lote que sale al registrar', (tester) async {
      await open(
        tester,
        ['movimientos.salida', 'centros_costo.ver'],
        'Salida',
        productType: 'simple',
        batches: _batchesBody([('L-A', 10), ('L-B', 12)]),
      );
      harness.adapter.on(
        'POST',
        '/movements/exit',
        status: 201,
        body: fixture('inventory/document_response.json'),
      );
      await pickOption(tester, 'Centro de costo', 'URG · Urgencias');
      await addQuantity(tester, '15');

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      final body =
          harness.adapter.callsTo('POST', '/movements/exit').single.data as Map;
      expect(body['items'], [
        {'generic_product_id': 5, 'quantity': 10.0, 'batch_id': 100},
        {'generic_product_id': 5, 'quantity': 5.0, 'batch_id': 101},
      ]);
    });

    testWidgets('con lote elegido solo suma ese lote', (tester) async {
      await open(
        tester,
        ['movimientos.salida', 'centros_costo.ver'],
        'Salida',
        productType: 'simple',
        batches: _batchesBody([('L-A', 10), ('L-B', 12)]),
      );
      await pickProduct(tester);
      await pickOption(tester, 'Lote', 'L-B · 12');
      await typeInto(tester, 'Cantidad', '13');
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);

      expect(
        find.text('La cantidad supera el stock disponible (12).'),
        findsOneWidget,
      );
    });

    testWidgets('al agregar, el foco vuelve al buscador de producto', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.salida', 'centros_costo.ver'],
        'Salida',
        productType: 'simple',
      );
      // «Motivo» fue el último campo enfocado antes de buscar el producto.
      await typeInto(tester, 'Motivo (opcional)', 'Prueba');
      await addQuantity(tester, '3');

      final search = tester.widget<EditableText>(
        find.descendant(
          of: find.widgetWithText(TextField, 'Producto'),
          matching: find.byType(EditableText),
        ),
      );
      expect(search.focusNode.hasFocus, isTrue);
      expect(
        search.controller.text,
        isEmpty,
        reason: 'listo para el siguiente',
      );
    });

    testWidgets('en un kit también acumula las cantidades repetidas', (
      tester,
    ) async {
      await open(tester, ['movimientos.salida', 'centros_costo.ver'], 'Salida');
      await addQuantity(tester, '5');

      await addQuantity(tester, '3');

      expect(
        find.text('Ya agregó 5 de este producto; solo quedan 2 disponibles.'),
        findsOneWidget,
      );
    });

    testWidgets('el documento del paciente solo aparece con centro externo', (
      tester,
    ) async {
      await open(tester, ['movimientos.salida', 'centros_costo.ver'], 'Salida');
      expect(find.text('Documento del paciente (opcional)'), findsNothing);

      await pickOption(tester, 'Centro de costo', 'CEX · Consulta externa');

      expect(find.text('Documento del paciente (opcional)'), findsOneWidget);
    });

    testWidgets('lote vencido (409): muestra el mensaje del servidor', (
      tester,
    ) async {
      await open(tester, ['movimientos.salida', 'centros_costo.ver'], 'Salida');
      harness.adapter.on(
        'POST',
        '/movements/exit',
        status: 409,
        body: errorBody(
          'No se puede mover stock de un lote vencido.',
          extra: {'error_code': 'EXPIRED_STOCK'},
        ),
      );
      await pickOption(tester, 'Centro de costo', 'URG · Urgencias');
      await pickProduct(tester);
      await typeInto(tester, 'Cantidad', '1');
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      expect(
        find.text('No se puede mover stock de un lote vencido.'),
        findsOneWidget,
      );
    });
  });

  group('ajuste', () {
    testWidgets('exige motivo y cantidad distinta de cero', (tester) async {
      await open(tester, ['movimientos.ajuste'], 'Ajuste');
      await pickProduct(tester);

      await typeInto(tester, 'Cantidad (negativa para restar)', '0');
      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      expect(
        find.text('Ingrese una cantidad distinta de cero.'),
        findsOneWidget,
      );
      expect(find.text('Este campo es obligatorio.'), findsWidgets);
      expect(harness.adapter.callsTo('POST', '/movements/adjustment'), isEmpty);
    });

    testWidgets('un ajuste negativo no puede superar el stock del almacén', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.ajuste'],
        'Ajuste',
        productType: 'simple',
      );
      await pickProduct(tester);
      await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
      await typeInto(tester, 'Cantidad (negativa para restar)', '-43');
      await typeInto(tester, 'Motivo', 'Conteo físico');

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      expect(
        find.text('La cantidad supera el stock disponible (42).'),
        findsOneWidget,
      );
      expect(harness.adapter.callsTo('POST', '/movements/adjustment'), isEmpty);
    });

    testWidgets('pide solo el producto hasta elegirlo', (tester) async {
      await open(tester, ['movimientos.ajuste'], 'Ajuste');

      expect(find.widgetWithText(TextField, 'Producto'), findsOneWidget);
      expect(find.text('Cantidad (negativa para restar)'), findsNothing);

      await pickProduct(tester);

      expect(find.text('Cantidad (negativa para restar)'), findsOneWidget);
    });

    testWidgets('registra un ajuste negativo', (tester) async {
      await open(tester, ['movimientos.ajuste'], 'Ajuste');
      harness.adapter.on(
        'POST',
        '/movements/adjustment',
        status: 201,
        body: fixture('inventory/line_response.json'),
      );
      await pickProduct(tester);
      await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
      await typeInto(tester, 'Cantidad (negativa para restar)', '-2');
      await typeInto(tester, 'Motivo', 'Conteo físico');

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      final body =
          harness.adapter.callsTo('POST', '/movements/adjustment').single.data
              as Map;
      expect(body['quantity'], -2.0);
      expect(body['reason'], 'Conteo físico');
      expect(body['warehouse_id'], 1);
      expect(body['location_id'], 100);
      expect(find.text('Movimiento registrado.'), findsOneWidget);
    });
  });

  group('traslado', () {
    testWidgets(
      'elige destino, agrega la línea y abre el comprobante pendiente',
      (tester) async {
        await open(tester, ['movimientos.transferir'], 'Traslado');
        harness.adapter
          ..on(
            'GET',
            '/warehouses/2/capacity',
            body: fixture('warehouse/capacity_response.json'),
          )
          ..on(
            'POST',
            '/movements/transfer',
            status: 201,
            body: fixture('inventory/document_response.json'),
          );

        await pickOption(tester, 'Almacén destino', 'Farmacia');
        await pickProduct(tester);
        await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
        await typeInto(tester, 'Cantidad', '4');
        await tester.tap(find.text('Agregar').last);
        await AppHarness.settle(tester);
        await tester.tap(find.text('Registrar'));
        await AppHarness.settle(tester);

        final body =
            harness.adapter.callsTo('POST', '/movements/transfer').single.data
                as Map;
        expect(body['warehouse_from_id'], 1);
        expect(body['warehouse_to_id'], 2);
        expect((body['items'] as List).single, {
          'product_variant_id': 50,
          'location_to_id': 100,
          'quantity': 4.0,
        });
        expect(find.text('PENDIENTE DE FIRMA'), findsOneWidget);
      },
    );

    testWidgets('no deja trasladar más de lo disponible en el origen', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.transferir'],
        'Traslado',
        productType: 'simple',
      );
      harness.adapter.on(
        'GET',
        '/warehouses/2/capacity',
        body: fixture('warehouse/capacity_response.json'),
      );
      await pickOption(tester, 'Almacén destino', 'Farmacia');
      await pickProduct(tester);
      await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');

      await typeInto(tester, 'Cantidad', '41');
      await tester.tap(find.text('Agregar').last);
      await AppHarness.settle(tester);

      expect(
        find.text('La cantidad supera el stock disponible (40).'),
        findsOneWidget,
      );
    });

    testWidgets('sin destino no muestra el buscador y lo explica', (
      tester,
    ) async {
      await open(tester, ['movimientos.transferir'], 'Traslado');

      expect(find.widgetWithText(TextField, 'Producto'), findsNothing);
      expect(
        find.text('Elija el almacén destino para agregar productos.'),
        findsOneWidget,
      );
    });
  });

  group('baja por vencimiento, pérdida y devolución', () {
    testWidgets('baja por vencimiento: exige lote y envía batch_id', (
      tester,
    ) async {
      await open(tester, ['movimientos.baja'], 'Baja por vencimiento');
      harness.adapter.on(
        'POST',
        '/movements/write-off',
        status: 201,
        body: fixture('inventory/line_response.json'),
      );
      await pickProduct(tester);

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);
      expect(find.text('Este campo es obligatorio.'), findsWidgets);
      expect(harness.adapter.callsTo('POST', '/movements/write-off'), isEmpty);

      await pickOption(tester, 'Lote', 'L-2025-09 · 2');
      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      final body =
          harness.adapter.callsTo('POST', '/movements/write-off').single.data
              as Map;
      expect(body, {'batch_id': 71, 'warehouse_id': 1});
    });

    testWidgets('pérdida: lote, ubicación, cantidad y motivo', (tester) async {
      await open(tester, ['movimientos.baja'], 'Pérdida');
      harness.adapter.on(
        'POST',
        '/movements/loss',
        status: 201,
        body: fixture('inventory/line_response.json'),
      );
      await pickProduct(tester);
      await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
      await pickOption(tester, 'Lote', 'L-2026-01 · 40');
      await typeInto(tester, 'Cantidad', '1');
      await typeInto(tester, 'Motivo', 'Rotura');

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      final body =
          harness.adapter.callsTo('POST', '/movements/loss').single.data as Map;
      expect(body['batch_id'], 70);
      expect(body['location_id'], 100);
      expect(body['quantity'], 1.0);
      expect(body['reason'], 'Rotura');
    });

    testWidgets('pérdida: no puede superar el saldo del lote', (tester) async {
      await open(
        tester,
        ['movimientos.baja'],
        'Pérdida',
        productType: 'simple',
      );
      await pickProduct(tester);
      await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
      await pickOption(tester, 'Lote', 'L-2026-01 · 40');
      await typeInto(tester, 'Cantidad', '41');
      await typeInto(tester, 'Motivo', 'Rotura');

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      expect(
        find.text('La cantidad supera el stock disponible (40).'),
        findsOneWidget,
      );
      expect(harness.adapter.callsTo('POST', '/movements/loss'), isEmpty);
    });

    testWidgets('devolución: el lote y la ubicación son opcionales', (
      tester,
    ) async {
      await open(tester, ['movimientos.devolucion'], 'Devolución');
      harness.adapter.on(
        'POST',
        '/movements/return',
        status: 201,
        body: fixture('inventory/line_response.json'),
      );
      await pickProduct(tester);
      await typeInto(tester, 'Cantidad', '2');

      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      final body =
          harness.adapter.callsTo('POST', '/movements/return').single.data
              as Map;
      expect(body, {
        'product_variant_id': 50,
        'warehouse_id': 1,
        'quantity': 2.0,
      });
    });

    Future<void> submitExpectingRequired(
      WidgetTester tester,
      String emptyMessage,
      String endpoint,
    ) async {
      await tester.tap(find.text('Registrar'));
      await AppHarness.settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(emptyMessage), findsOneWidget);
      expect(find.text('Este campo es obligatorio.'), findsWidgets);
      expect(harness.adapter.callsTo('POST', endpoint), isEmpty);
    }

    testWidgets('baja por vencimiento sin lotes: lo marca y no envía', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.baja'],
        'Baja por vencimiento',
        batches: _batchesBody([]),
      );
      await pickProduct(tester);

      await submitExpectingRequired(
        tester,
        'No hay lotes disponibles.',
        '/movements/write-off',
      );
    });

    testWidgets('pérdida sin lotes: lo marca y no envía', (tester) async {
      await open(
        tester,
        ['movimientos.baja'],
        'Pérdida',
        batches: _batchesBody([]),
      );
      await pickProduct(tester);
      await pickOption(tester, 'Ubicación', 'Zona fría · Estante A1');
      await typeInto(tester, 'Cantidad', '1');
      await typeInto(tester, 'Motivo', 'Rotura');

      await submitExpectingRequired(
        tester,
        'No hay lotes disponibles.',
        '/movements/loss',
      );
    });

    testWidgets('ajuste en un almacén sin ubicaciones: no envía', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.ajuste'],
        'Ajuste',
        capacity: _capacityWithoutLocations(),
      );
      await pickProduct(tester);
      await typeInto(tester, 'Cantidad (negativa para restar)', '1');
      await typeInto(tester, 'Motivo', 'Conteo físico');

      await submitExpectingRequired(
        tester,
        'Este almacén no tiene ubicaciones.',
        '/movements/adjustment',
      );
    });

    testWidgets('devolución de un producto sin variantes: no envía', (
      tester,
    ) async {
      await open(
        tester,
        ['movimientos.devolucion'],
        'Devolución',
        withVariants: false,
      );
      await pickProduct(tester);
      await typeInto(tester, 'Cantidad', '2');

      await submitExpectingRequired(
        tester,
        'Este producto no tiene variantes.',
        '/movements/return',
      );
    });
  });
}
