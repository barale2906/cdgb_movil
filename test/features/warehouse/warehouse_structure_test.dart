import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/text_scale.dart';

const _menu = 'auth/menu_catalog_response.json';
const List<String> _warehouseOnly = ['almacenes.ver', 'almacenes.crear'];
const List<String> _all = [
  ..._warehouseOnly,
  'zonas.crear',
  'ubicaciones.crear',
];

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await AppHarness.settle(tester, frames: 2);
    await tester.tap(finder);
    await AppHarness.settle(tester);
  }

  Future<void> openNewWarehouse(
    WidgetTester tester, {
    List<String> permissions = _all,
    bool tallScreen = true,
  }) async {
    if (tallScreen) {
      tester.view
        ..physicalSize = const Size(800, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    harness
      ..stubSignedInUser(permissions: permissions, menu: _menu)
      ..storeSession();
    harness.adapter.on(
      'GET',
      '/sites',
      body: fixture('sites/sites_response.json'),
    );
    await harness.pump(tester);
    await tester.tap(find.text('Almacenes').last);
    await AppHarness.settle(tester);
    await tap(tester, find.text('Nuevo almacén'));
  }

  Future<void> fillWarehouse(WidgetTester tester) async {
    await enterField(tester, 'Nombre', 'Anexo');
    await pickOption(tester, 'Sede', 'Anexo');
  }

  /// Botón [label] de la pantalla que está encima.
  Future<void> press(WidgetTester tester, String label) =>
      tap(tester, find.text(label).last);

  Future<void> addLocation(WidgetTester tester, String name) async {
    await press(tester, 'Agregar ubicación');
    await enterField(tester, 'Nombre', name);
    await press(tester, 'Agregar ubicación');
  }

  Future<void> addZone(WidgetTester tester, String name) async {
    await press(tester, 'Agregar zona');
    await enterField(tester, 'Nombre', name);
    await press(tester, 'Agregar zona');
  }

  void stubCreation() => harness.adapter.on(
    'POST',
    '/warehouses',
    status: 201,
    body: fixture('warehouse/warehouse_with_zones_response.json'),
  );

  Map<String, dynamic> sent() =>
      harness.adapter.callsTo('POST', '/warehouses').single.data
          as Map<String, dynamic>;

  testWidgets('crea el almacén con sus zonas y ubicaciones en un envío', (
    tester,
  ) async {
    stubCreation();
    await openNewWarehouse(tester);
    await fillWarehouse(tester);

    await press(tester, 'Agregar zona');
    await enterField(tester, 'Nombre', 'Zona fría');
    await pickOption(tester, 'Tipo de zona', 'Refrigerado');
    await enterField(tester, 'Temperatura mínima (°C)', '2');
    await enterField(tester, 'Temperatura máxima (°C)', '8');
    await press(tester, 'Agregar ubicación');
    await enterField(tester, 'Nombre', 'Estante A');
    await enterField(tester, 'Alto (cm)', '10');
    await enterField(tester, 'Ancho (cm)', '20');
    await enterField(tester, 'Largo (cm)', '30');
    await press(tester, 'Agregar ubicación');
    await press(tester, 'Agregar zona');

    expect(find.text('Refrigerado · 1 ubicación'), findsOneWidget);
    expect(harness.adapter.callsTo('POST', '/warehouses'), isEmpty);
    await press(tester, 'Crear almacén');

    expect(sent()['zones'], [
      {
        'name': 'Zona fría',
        'code': 'ZONA-FRIA',
        'type': 'cold',
        'temp_min': 2.0,
        'temp_max': 8.0,
        'humidity_min': null,
        'humidity_max': null,
        'description': null,
        'locations': [
          {
            'name': 'Estante A',
            'code': 'ESTANTE-A',
            'volume_cm3': 6000.0,
            'max_weight_kg': null,
            'description': null,
          },
        ],
      },
    ]);
    expect(find.textContaining('Almacén creado'), findsOneWidget);
  });

  testWidgets('no deja repetir el código de una zona ni de una ubicación', (
    tester,
  ) async {
    await openNewWarehouse(tester);
    await addZone(tester, 'Zona fría');

    await press(tester, 'Agregar zona');
    await enterField(tester, 'Nombre', 'zona fria');
    await addLocation(tester, 'Estante');
    await press(tester, 'Agregar ubicación');
    await enterField(tester, 'Nombre', 'Otro');
    await enterField(tester, 'Código', 'estante');
    await press(tester, 'Agregar ubicación');
    expect(find.textContaining('El código «estante»'), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await AppHarness.settle(tester);
    await press(tester, 'Agregar zona');

    expect(find.textContaining('El código «ZONA-FRIA»'), findsOneWidget);
    expect(find.text('Nueva zona'), findsOneWidget);
  });

  testWidgets('corrige una zona y el código sigue al nombre', (tester) async {
    stubCreation();
    await openNewWarehouse(tester);
    await fillWarehouse(tester);
    await addZone(tester, 'Zona fría');

    await press(tester, 'Zona fría');
    await enterField(tester, 'Nombre', 'Zona seca');
    await press(tester, 'Aceptar');
    await press(tester, 'Crear almacén');

    expect(sent()['zones'], [
      allOf(
        containsPair('name', 'Zona seca'),
        containsPair('code', 'ZONA-SECA'),
      ),
    ]);
  });

  testWidgets('quitar una zona con ubicaciones pide confirmación', (
    tester,
  ) async {
    stubCreation();
    await openNewWarehouse(tester);
    await fillWarehouse(tester);
    await press(tester, 'Agregar zona');
    await enterField(tester, 'Nombre', 'Zona fría');
    await addLocation(tester, 'Estante A');
    await addLocation(tester, 'Estante B');
    await tap(tester, find.byTooltip('Quitar Estante B'));
    await press(tester, 'Agregar zona');

    await tap(tester, find.byTooltip('Quitar Zona fría'));
    await press(tester, 'Cancelar');
    expect(find.text('Ambiente · 1 ubicación'), findsOneWidget);

    await tap(tester, find.byTooltip('Quitar Zona fría'));
    await press(tester, 'Eliminar zona');
    await press(tester, 'Crear almacén');

    expect(sent(), isNot(contains('zones')));
  });

  testWidgets('el rechazo del servidor se señala en su zona', (tester) async {
    harness.adapter.on(
      'POST',
      '/warehouses',
      status: 422,
      body: {
        'success': false,
        'message': 'Error de validación.',
        'errors': {
          'zones.0.name': ['El nombre de cada zona es obligatorio.'],
        },
      },
    );
    await openNewWarehouse(tester);
    await fillWarehouse(tester);
    await addZone(tester, 'Zona fría');
    await press(tester, 'Crear almacén');

    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Zona fría'),
        matching: find.text('El nombre de cada zona es obligatorio.'),
      ),
      findsOneWidget,
    );
    expect(harness.adapter.callsTo('POST', '/warehouses'), hasLength(1));
  });

  testWidgets('no admite medidas que el servidor no puede guardar', (
    tester,
  ) async {
    await openNewWarehouse(tester);
    await press(tester, 'Agregar zona');
    await enterField(tester, 'Nombre', 'Zona');
    await enterField(tester, 'Temperatura máxima (°C)', '1000');
    await press(tester, 'Agregar zona');

    expect(find.textContaining('999,99'), findsOneWidget);
    expect(find.text('Nueva zona'), findsOneWidget);
  });

  testWidgets('sin permiso de zonas no las ofrece', (tester) async {
    await openNewWarehouse(tester, permissions: _warehouseOnly);

    expect(find.text('Agregar zona'), findsNothing);
  });

  testWidgets('sin permiso de ubicaciones solo permite zonas', (tester) async {
    await openNewWarehouse(
      tester,
      permissions: [..._warehouseOnly, 'zonas.crear'],
    );
    await press(tester, 'Agregar zona');

    expect(find.text('Agregar ubicación'), findsNothing);
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openNewWarehouse(tester, tallScreen: false);
    await press(tester, 'Agregar zona');
    await enterField(tester, 'Nombre', 'Zona de almacenamiento refrigerado');
    await addLocation(tester, 'Estantería metálica del fondo');
    await press(tester, 'Agregar zona');

    expect(tester.takeException(), isNull);
  });
}
