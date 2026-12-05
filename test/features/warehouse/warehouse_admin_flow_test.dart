import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/text_scale.dart';

const _menu = 'auth/menu_catalog_response.json';
const List<String> _read = ['almacenes.ver', 'zonas.ver', 'ubicaciones.ver'];
const List<String> _all = [
  ..._read,
  'almacenes.crear',
  'almacenes.editar',
  'almacenes.eliminar',
  'almacenes.asignar',
  'zonas.crear',
  'zonas.editar',
  'zonas.eliminar',
  'ubicaciones.crear',
  'ubicaciones.editar',
  'ubicaciones.eliminar',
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

  Future<void> openWarehouses(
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
    harness.adapter
      ..on('GET', '/sites', body: fixture('sites/sites_response.json'))
      ..on(
        'GET',
        '/warehouses/1/capacity',
        body: fixture('warehouse/capacity_response.json'),
      )
      ..on('GET', '/zones', body: fixture('monitoring/zones_response.json'))
      ..on(
        'GET',
        '/warehouses/1',
        body: fixture('warehouse/warehouse_response.json'),
      )
      ..on('GET', '/zones/10', body: fixture('warehouse/zone_response.json'))
      ..on(
        'GET',
        '/locations/100',
        body: fixture('warehouse/location_response.json'),
      )
      ..on(
        'GET',
        '/warehouses/1/users',
        body: fixture('warehouse/users_response.json'),
      );
    await harness.pump(tester);
    await tester.tap(find.text('Almacenes').last);
    await AppHarness.settle(tester);
  }

  Future<void> openDetail(
    WidgetTester tester, {
    List<String> permissions = _all,
  }) async {
    await openWarehouses(tester, permissions: permissions);
    await tap(tester, find.text('Bodega Central').last);
  }

  Future<void> openWarehouseMenu(WidgetTester tester, String option) async {
    await tap(
      tester,
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byWidgetPredicate((w) => w is PopupMenuButton),
      ),
    );
    await tap(tester, find.text(option).last);
  }

  Future<void> openLocationMenu(WidgetTester tester, String option) async {
    await tap(tester, find.text('Zona fría'));
    await tap(tester, find.byTooltip('Opciones de Estante A1'));
    await tap(tester, find.text(option).last);
  }

  Object? sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data;

  group('permisos', () {
    testWidgets('solo con lectura no hay acciones de gestión', (tester) async {
      await openWarehouses(tester, permissions: _read);
      expect(find.text('Nuevo almacén'), findsNothing);

      await tap(tester, find.text('Bodega Central').last);
      await tap(tester, find.text('Zona fría'));

      expect(find.byWidgetPredicate((w) => w is PopupMenuButton), findsNothing);
      expect(find.text('Agregar zona'), findsNothing);
      expect(find.text('Agregar ubicación'), findsNothing);
      expect(find.text('Editar zona'), findsNothing);
      expect(find.text('Eliminar zona'), findsNothing);
    });

    testWidgets('la ruta de alta exige su permiso', (tester) async {
      await openWarehouses(tester, permissions: _read);

      GoRouter.of(
        tester.element(find.text('Bodega Central').last),
      ).go('/warehouses/new');
      await AppHarness.settle(tester);

      expect(find.text('Crear almacén'), findsNothing);
    });
  });

  group('almacenes', () {
    testWidgets('busca por nombre o código', (tester) async {
      await openWarehouses(tester);

      await tester.enterText(find.byType(TextField), 'fa');
      await AppHarness.settle(tester);

      expect(find.text('Farmacia'), findsWidgets);
      expect(find.widgetWithText(ListTile, 'Bodega Central'), findsNothing);
    });

    testWidgets('crea uno y avisa si no le queda asignado', (tester) async {
      harness.adapter.on(
        'POST',
        '/warehouses',
        status: 201,
        body: envelope({'id': 3, 'name': 'Anexo', 'code': 'ANEXO'}),
      );
      await openWarehouses(tester);
      await tap(tester, find.text('Nuevo almacén'));
      await tap(tester, find.text('Crear almacén'));
      expect(find.text('Este campo es obligatorio.'), findsNWidgets(2));

      await enterField(tester, 'Nombre', 'Anexo');
      await pickOption(tester, 'Sede', 'Anexo');
      await tap(tester, find.text('Crear almacén'));

      expect(sent('POST', '/warehouses'), {
        'name': 'Anexo',
        'site_id': 2,
        'address': null,
        'description': null,
      });
      expect(
        find.textContaining('Aún no está asignado a usted'),
        findsOneWidget,
      );
      expect(harness.adapter.callsTo('GET', '/warehouses'), hasLength(2));
    });

    testWidgets('al editar conserva el código', (tester) async {
      harness.adapter.on('PUT', '/warehouses/1', body: envelope(null));
      await openDetail(tester);
      await openWarehouseMenu(tester, 'Editar almacén');

      await enterField(tester, 'Nombre', 'Bodega Principal');
      await tap(tester, find.text('Guardar'));

      expect(sent('PUT', '/warehouses/1'), {
        'name': 'Bodega Principal',
        'site_id': 1,
        'code': 'BC',
        'address': 'Calle 1',
        'description': null,
        'is_active': true,
      });
      expect(find.text('Almacén actualizado.'), findsOneWidget);
    });

    testWidgets('se puede desactivar al editar', (tester) async {
      harness.adapter.on('PUT', '/warehouses/1', body: envelope(null));
      await openDetail(tester);
      await openWarehouseMenu(tester, 'Editar almacén');

      await tap(tester, find.text('Almacén activo'));
      await tap(tester, find.text('Guardar'));

      expect(
        sent('PUT', '/warehouses/1'),
        containsPair('is_active', false),
      );
    });

    testWidgets('eliminar advierte de las existencias y vuelve a la lista', (
      tester,
    ) async {
      harness.adapter.on('DELETE', '/warehouses/1', body: envelope(null));
      await openDetail(tester);
      await openWarehouseMenu(tester, 'Eliminar almacén');

      expect(find.textContaining('Tiene existencias'), findsOneWidget);
      await tap(tester, find.text('Eliminar almacén').last);

      expect(harness.adapter.callsTo('DELETE', '/warehouses/1'), hasLength(1));
      expect(find.text('Almacén eliminado.'), findsOneWidget);
      expect(find.text('Nuevo almacén'), findsOneWidget);
    });

    testWidgets('si el servidor lo rechaza, explica y no se mueve', (
      tester,
    ) async {
      harness.adapter.on(
        'DELETE',
        '/warehouses/1',
        status: 409,
        body: errorBody('El almacén tiene movimientos abiertos.'),
      );
      await openDetail(tester);
      await openWarehouseMenu(tester, 'Eliminar almacén');
      await tap(tester, find.text('Eliminar almacén').last);

      expect(
        find.text('El almacén tiene movimientos abiertos.'),
        findsOneWidget,
      );
      expect(find.text('Zona fría'), findsOneWidget);
    });

    testWidgets('lista los usuarios con acceso', (tester) async {
      await openDetail(tester);
      await openWarehouseMenu(tester, 'Usuarios con acceso');

      expect(find.text('Persona Prueba'), findsOneWidget);
      expect(find.text('jefe_almacen'), findsOneWidget);
      expect(find.text('INACTIVO'), findsOneWidget);
    });
  });

  group('zonas', () {
    testWidgets('muestra tipo y condiciones', (tester) async {
      await openDetail(tester);
      await tap(tester, find.text('Zona fría'));

      expect(find.textContaining('Refrigerado'), findsOneWidget);
      expect(find.textContaining('temperatura 2–8 °C'), findsOneWidget);
    });

    testWidgets('crea una zona generando el código y valida el rango', (
      tester,
    ) async {
      harness.adapter.on('POST', '/zones', status: 201, body: envelope(null));
      await openDetail(tester);
      await tap(tester, find.text('Agregar zona'));

      await enterField(tester, 'Nombre', 'Cuarto frío 2');
      await pickOption(tester, 'Tipo de zona', 'Refrigerado');
      await enterField(tester, 'Temperatura mínima (°C)', '8');
      await enterField(tester, 'Temperatura máxima (°C)', '2');
      await tap(tester, find.text('Crear zona'));
      expect(
        find.text('El máximo no puede ser menor que el mínimo.'),
        findsOneWidget,
      );
      expect(harness.adapter.callsTo('POST', '/zones'), isEmpty);

      await enterField(tester, 'Temperatura mínima (°C)', '-4,5');
      await tap(tester, find.text('Crear zona'));

      expect(sent('POST', '/zones'), {
        'warehouse_id': 1,
        'name': 'Cuarto frío 2',
        'code': 'CUARTO-FRIO-2',
        'type': 'cold',
        'temp_min': -4.5,
        'temp_max': 2.0,
        'humidity_min': null,
        'humidity_max': null,
        'description': null,
      });
      expect(find.text('Zona guardada.'), findsOneWidget);
      expect(
        harness.adapter.callsTo('GET', '/warehouses/1/capacity'),
        hasLength(2),
      );
    });

    testWidgets('edita partiendo de los datos del servidor', (tester) async {
      harness.adapter.on('PUT', '/zones/10', body: envelope(null));
      await openDetail(tester);
      await tap(tester, find.text('Zona fría'));
      await tap(tester, find.text('Editar zona'));

      await enterField(tester, 'Temperatura máxima (°C)', '6');
      await tap(tester, find.text('Guardar'));

      expect(
        sent('PUT', '/zones/10'),
        allOf(
          containsPair('code', 'ZF'),
          containsPair('temp_min', 2.0),
          containsPair('temp_max', 6.0),
          containsPair('description', 'Neveras'),
        ),
      );
    });

    testWidgets('elimina tras confirmar', (tester) async {
      harness.adapter.on('DELETE', '/zones/10', body: envelope(null));
      await openDetail(tester);
      await tap(tester, find.text('Zona fría'));
      await tap(tester, find.text('Eliminar zona'));
      await tap(tester, find.text('Eliminar zona').last);

      expect(harness.adapter.callsTo('DELETE', '/zones/10'), hasLength(1));
      expect(find.text('Zona eliminada.'), findsOneWidget);
    });
  });

  group('ubicaciones', () {
    testWidgets('calcula el volumen con las medidas', (tester) async {
      harness.adapter.on(
        'POST',
        '/locations',
        status: 201,
        body: envelope(null),
      );
      await openDetail(tester);
      await tap(tester, find.text('Zona fría'));
      await tap(tester, find.text('Agregar ubicación'));

      await enterField(tester, 'Nombre', 'Estante B');
      await enterField(tester, 'Alto (cm)', '10');
      await enterField(tester, 'Ancho (cm)', '20');
      await enterField(tester, 'Largo (cm)', '30');
      await tap(tester, find.text('Crear ubicación'));

      expect(sent('POST', '/locations'), {
        'zone_id': 10,
        'name': 'Estante B',
        'code': 'ESTANTE-B',
        'volume_cm3': 6000.0,
        'max_weight_kg': null,
        'description': null,
      });
      expect(find.text('Ubicación guardada.'), findsOneWidget);
    });

    testWidgets('edita una ubicación', (tester) async {
      harness.adapter.on('PUT', '/locations/100', body: envelope(null));
      await openDetail(tester);
      await openLocationMenu(tester, 'Editar ubicación');

      await enterField(tester, 'Peso máximo (kg)', '250');
      await tap(tester, find.text('Guardar'));

      expect(
        sent('PUT', '/locations/100'),
        allOf(
          containsPair('zone_id', 10),
          containsPair('code', 'A1'),
          containsPair('volume_cm3', 500000.0),
          containsPair('max_weight_kg', 250.0),
        ),
      );
    });

    testWidgets('un timeout pide revisar antes de repetir', (tester) async {
      harness.adapter.onError(
        'DELETE',
        '/locations/100',
        DioExceptionType.receiveTimeout,
      );
      await openDetail(tester);
      await openLocationMenu(tester, 'Eliminar ubicación');
      await tap(tester, find.text('Eliminar ubicación').last);

      expect(find.textContaining('pudo haberse guardado'), findsOneWidget);
      expect(
        harness.adapter.callsTo('DELETE', '/locations/100'),
        hasLength(1),
      );
    });
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openWarehouses(tester, tallScreen: false);
    await tap(tester, find.text('Bodega Central').last);
    await tap(tester, find.text('Zona fría'));
    await tap(tester, find.text('Editar zona'));

    expect(tester.takeException(), isNull);
  });
}
