import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/features/inventory/application/available_quantity.dart';
import 'package:sga_bojanini/features/inventory/data/batch.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';

const _summaryPath = '/movement-documents/pending-signatures/summary';

Map<String, dynamic> _summary({
  int total = 0,
  int warning = 0,
  int overdue = 0,
  int assigned = 0,
}) => envelope({
  'total': total,
  'warning': warning,
  'overdue': overdue,
  'assigned_to_me': assigned,
  'warning_days': 20,
  'overdue_days': 30,
});

/// Comprobante pendiente asignado al usuario de la fixture (id 42).
Map<String, dynamic> _assigned({int days = 31, String level = 'overdue'}) {
  final data =
      fixture('inventory/document_response.json')['data']
          as Map<String, dynamic>;
  return data..addAll({
    'days_pending': days,
    'alert_level': level,
    'assigned_receiver_id': 42,
    'assigned_receiver_name': 'Usuario Prueba',
  });
}

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness(initialPrefs: {'active_warehouse_id': 1}));

  Future<void> openHome(
    WidgetTester tester, {
    required List<String> permissions,
    required Map<String, dynamic> summary,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_inventory_response.json',
      )
      ..stubInventoryReads()
      ..storeSession();
    harness.adapter
      ..on('GET', _summaryPath, body: summary)
      ..on(
        'GET',
        '/movement-documents/assigned-to-me',
        body: pagedBody([_assigned()]),
      )
      ..on(
        'GET',
        '/movement-documents/pending-signatures',
        body: pagedBody([_assigned()]),
      )
      ..on(
        'GET',
        '/movement-documents/900/reception',
        body: envelope(_assigned()),
      )
      ..on(
        'GET',
        '/auth/me/signature',
        body: fixture('inventory/signature_response.json'),
      );
    await harness.pump(tester);
  }

  testWidgets('sin pendientes no muestra avisos', (tester) async {
    await openHome(
      tester,
      permissions: ['stock.ver', 'almacenes.ver'],
      summary: _summary(),
    );

    expect(find.text('Ver'), findsNothing);
    expect(find.byTooltip('Pendientes de firma: 0'), findsNothing);
  });

  testWidgets('avisa los vencidos y lleva a la lista de pendientes', (
    tester,
  ) async {
    await openHome(
      tester,
      permissions: ['stock.ver', 'almacenes.ver'],
      summary: _summary(total: 3, warning: 2, overdue: 1),
    );

    expect(
      find.text('1 comprobante lleva 30 días o más sin firmar.'),
      findsOneWidget,
    );
    expect(
      find.byTooltip('Pendientes de firma: 3, vencidos: 1'),
      findsOneWidget,
    );

    await tester.tap(find.text('Ver'));
    await AppHarness.settle(tester);

    expect(find.text('De mis almacenes'), findsOneWidget);
    expect(find.text('VENCIDO: 31 DÍAS'), findsNWidgets(2));
  });

  testWidgets('quien recibe firma sin permiso de inventario', (tester) async {
    await openHome(
      tester,
      permissions: [],
      summary: _summary(assigned: 1),
    );
    harness.adapter.on(
      'POST',
      '/movement-documents/900/sign-reception',
      body: envelope(null),
    );

    await tester.tap(find.text('Ver'));
    await AppHarness.settle(tester);
    expect(find.text('De mis almacenes'), findsNothing);
    expect(
      harness.adapter.callsTo('GET', '/movement-documents/pending-signatures'),
      isEmpty,
    );

    await tester.tap(find.text('SAL-2026-000123'));
    await AppHarness.settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Firmar recepción'));
    await AppHarness.settle(tester);

    expect(
      harness.adapter
          .callsTo('POST', '/movement-documents/900/sign-reception')
          .single
          .data,
      <String, dynamic>{},
    );
    expect(find.text('Recepción firmada.'), findsOneWidget);
  });

  test('lo apartado por pendientes no se puede volver a pedir', () {
    final batch = Batch.fromJson({
      'id': 1,
      'lot_number': 'L-1',
      'quantity_available': 10,
      'quantity_reserved': 7,
      'quantity_free': 3,
      'status': 'active',
    });

    expect(availableQuantity([batch], StockLimit.dispatchable), 3);
    expect(allocateFefo([batch], 4), isNull);
  });
}
