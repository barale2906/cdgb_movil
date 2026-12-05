import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _warehouse = ['almacenes.ver', 'almacenes.crear'];
const List<String> _manage = [
  ..._warehouse,
  'sedes.ver',
  'sedes.crear',
  'sedes.editar',
  'sedes.eliminar',
];

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Map<String, dynamic> site(int id, String name) => {
    'id': id,
    'name': name,
    'address': null,
    'is_active': true,
    'warehouses_count': 0,
    'assets_count': 0,
    'places': <Object>[],
  };

  void stubSites(List<Map<String, dynamic>> sites) =>
      harness.adapter.on('GET', '/sites', body: envelope(sites));

  Future<void> openWarehouses(
    WidgetTester tester, {
    List<String> permissions = _manage,
    bool tallScreen = true,
  }) async {
    if (tallScreen) useTallScreen(tester);
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_catalog_response.json',
      )
      ..storeSession();
    await harness.pump(tester);
    await tester.tap(find.text('Almacenes').last);
    await AppHarness.settle(tester);
  }

  Future<void> openNewWarehouse(
    WidgetTester tester, {
    List<String> permissions = _manage,
    bool tallScreen = true,
  }) async {
    await openWarehouses(
      tester,
      permissions: permissions,
      tallScreen: tallScreen,
    );
    await tapAndSettle(tester, find.text('Nuevo almacén'));
  }

  Map<String, dynamic> sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data as Map<String, dynamic>;

  testWidgets('con una sola sede el almacén nuevo la toma', (tester) async {
    stubSites([site(1, 'Clínica')]);
    harness.adapter.on(
      'POST',
      '/warehouses',
      status: 201,
      body: envelope({'id': 3, 'name': 'Anexo'}),
    );
    await openNewWarehouse(tester, permissions: _warehouse);

    expect(find.byTooltip('Gestionar sedes'), findsNothing);
    await enterField(tester, 'Nombre', 'Anexo');
    await tapAndSettle(tester, find.text('Crear almacén'));

    expect(sent('POST', '/warehouses')['site_id'], 1);
  });

  testWidgets('la lista de almacenes abre la gestión de sedes', (tester) async {
    stubSites([site(1, 'Clínica')]);
    await openWarehouses(tester);
    await tapAndSettle(tester, find.widgetWithText(OutlinedButton, 'Sedes'));

    expect(find.text('Clínica'), findsOneWidget);
    expect(find.text('Nueva sede'), findsOneWidget);
  });

  testWidgets('sin permisos de sedes la lista no ofrece gestionarlas', (
    tester,
  ) async {
    await openWarehouses(tester, permissions: _warehouse);

    expect(find.widgetWithText(OutlinedButton, 'Sedes'), findsNothing);
  });

  testWidgets('una búsqueda sin coincidencias lo explica', (tester) async {
    await openWarehouses(tester);
    await tester.enterText(find.byType(TextField), 'no existe');
    await AppHarness.settle(tester);

    expect(
      find.text('Ningún almacén coincide con la búsqueda.'),
      findsOneWidget,
    );
  });

  testWidgets('con varias sedes exige elegir una', (tester) async {
    stubSites([site(1, 'Clínica'), site(2, 'Norte')]);
    await openNewWarehouse(tester);
    await enterField(tester, 'Nombre', 'Anexo');
    await tapAndSettle(tester, find.text('Crear almacén'));

    expect(find.text('Este campo es obligatorio.'), findsOneWidget);
    expect(harness.adapter.callsTo('POST', '/warehouses'), isEmpty);
  });

  testWidgets('crea una sede desde el almacén, que queda elegida sin perder lo '
      'escrito', (tester) async {
    stubSites([site(1, 'Clínica'), site(2, 'Norte')]);
    harness.adapter
      ..on('POST', '/sites', status: 201, body: envelope({'id': 3}))
      ..on(
        'POST',
        '/warehouses',
        status: 201,
        body: envelope({'id': 4, 'name': 'Anexo'}),
      );
    await openNewWarehouse(tester);
    await enterField(tester, 'Nombre', 'Anexo');

    await tapAndSettle(tester, find.byTooltip('Gestionar sedes'));
    await tapAndSettle(tester, find.text('Nueva sede'));
    await enterField(tester, 'Nombre', 'Sur');
    stubSites([site(1, 'Clínica'), site(2, 'Norte'), site(3, 'Sur')]);
    await tapAndSettle(tester, find.text('Crear sede'));

    expect(sent('POST', '/sites'), {
      'name': 'Sur',
      'address': null,
      'is_active': true,
    });

    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, find.text('Crear almacén'));

    final warehouse = sent('POST', '/warehouses');
    expect(warehouse['name'], 'Anexo');
    expect(warehouse['site_id'], 3);
  });

  testWidgets('edita una sede', (tester) async {
    stubSites([site(1, 'Clínica')]);
    harness.adapter.on('PUT', '/sites/1', body: envelope(null));
    await openNewWarehouse(tester);
    await tapAndSettle(tester, find.byTooltip('Gestionar sedes'));
    await tapAndSettle(tester, find.byTooltip('Opciones de Clínica'));
    await tapAndSettle(tester, find.text('Editar').last);
    await enterField(tester, 'Dirección', 'Cra. 11 #94a-34');
    await tapAndSettle(tester, find.text('Guardar'));

    expect(sent('PUT', '/sites/1'), {
      'name': 'Clínica',
      'address': 'Cra. 11 #94a-34',
      'is_active': true,
    });
    expect(find.text('Sede actualizada.'), findsOneWidget);
  });

  testWidgets('si la sede tiene registros, explica por qué no se elimina', (
    tester,
  ) async {
    stubSites([site(1, 'Clínica')]);
    harness.adapter.on(
      'DELETE',
      '/sites/1',
      status: 409,
      body: errorBody('No se puede eliminar la sede: tiene almacenes.'),
    );
    await openNewWarehouse(tester);
    await tapAndSettle(tester, find.byTooltip('Gestionar sedes'));
    await tapAndSettle(tester, find.byTooltip('Opciones de Clínica'));
    await tapAndSettle(tester, find.text('Eliminar').last);
    await tapAndSettle(tester, find.text('Eliminar sede').last);

    expect(find.textContaining('tiene almacenes'), findsOneWidget);
  });

  testWidgets('la ruta de alta de sedes exige su permiso', (tester) async {
    stubSites([site(1, 'Clínica')]);
    await openNewWarehouse(tester, permissions: _warehouse);

    GoRouter.of(tester.element(find.text('Crear almacén'))).go('/sites/new');
    await AppHarness.settle(tester);

    expect(find.text('Crear sede'), findsNothing);
  });

  testWidgets('desde el alta de un activo crea la sede y ofrece agregarle un '
      'sitio', (tester) async {
    useTallScreen(tester);
    harness
      ..stubSignedInUser(
        permissions: [
          'activos.ver',
          'activos.crear',
          'activos_catalogos.crear',
          'sedes.ver',
          'sedes.crear',
        ],
        menu: 'auth/menu_assets_response.json',
      )
      ..stubAssetsReads()
      ..storeSession();
    stubSites([site(1, 'Sede Principal')]);
    harness.adapter.on(
      'POST',
      '/sites',
      status: 201,
      body: envelope({'id': 3}),
    );
    await harness.pump(tester);
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Activos'),
      ),
    );
    await tapAndSettle(tester, find.byTooltip('Nuevo activo'));
    await enterField(tester, 'Nombre', 'Bomba');

    await tapAndSettle(tester, find.byTooltip('Gestionar sedes'));
    await tapAndSettle(tester, find.text('Nueva sede'));
    await enterField(tester, 'Nombre', 'Sur');
    final filters = fixture('assets/filters_response.json');
    ((filters['data'] as Map<String, dynamic>)['sites'] as List<dynamic>).add(
      {'id': 3, 'name': 'Sur', 'places': <Object>[]},
    );
    harness.adapter.on('GET', '/assets/filters', body: filters);
    await tapAndSettle(tester, find.text('Crear sede'));
    await tapAndSettle(tester, find.byType(BackButton));

    expect(find.text('Bomba'), findsOneWidget);
    expect(find.text('Sur'), findsOneWidget);
    expect(find.text('Agregar sitio'), findsOneWidget);
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    stubSites([site(1, 'Clínica Bojanini sede principal de la institución')]);
    await openWarehouses(tester, tallScreen: false);
    expect(tester.takeException(), isNull);
    await tapAndSettle(tester, find.widgetWithText(OutlinedButton, 'Sedes'));

    expect(tester.takeException(), isNull);
  });
}
