import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _read = ['sensores.ver', 'lecturas.ver', 'lecturas.crear'];
const List<String> _assign = [..._read, 'sensores.asignar', 'usuarios.ver'];

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> openSensor(
    WidgetTester tester, {
    List<String> permissions = _assign,
    bool tallScreen = true,
  }) async {
    if (tallScreen) useTallScreen(tester);
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_monitoring_response.json',
      )
      ..storeSession();
    harness.adapter
      ..on('GET', '/sensors', body: fixture('monitoring/sensors_response.json'))
      ..on(
        'GET',
        '/sensors/1/readings',
        body: fixture('monitoring/readings_response.json'),
      )
      ..on(
        'GET',
        '/sensors/1/trend',
        body: fixture('monitoring/trend_response.json'),
      )
      ..on(
        'GET',
        '/sensors/1/statistics',
        body: fixture('monitoring/statistics_response.json'),
      )
      ..on('GET', '/users', body: fixture('admin/users_response.json'))
      ..on(
        'GET',
        '/sensors/1/users',
        body: envelope([
          {'id': 7, 'name': 'Ana Prueba'},
        ]),
      )
      ..on(
        'GET',
        '/users/7/sensors',
        body: envelope([
          {'id': 1, 'name': 'Nevera farmacia'},
          {'id': 2, 'name': 'Higrómetro bodega'},
        ]),
      )
      ..on(
        'GET',
        '/users/9/sensors',
        body: envelope([
          {'id': 2, 'name': 'Higrómetro bodega'},
        ]),
      );
    await harness.pump(tester);
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Más'),
      ),
    );
    await tapAndSettle(tester, find.text('Monitoreo').last);
    await tapAndSettle(tester, find.text('Nevera farmacia'));
  }

  Future<void> openUsers(WidgetTester tester) async {
    await tapAndSettle(
      tester,
      find.byWidgetPredicate((w) => w is PopupMenuButton),
    );
    await tapAndSettle(tester, find.text('Usuarios con acceso'));
  }

  Object? sent(int userId) =>
      harness.adapter.callsTo('PUT', '/users/$userId/sensors').single.data;

  testWidgets('dar y quitar acceso conserva los demás equipos', (
    tester,
  ) async {
    harness.adapter
      ..on('PUT', '/users/7/sensors', body: envelope(null))
      ..on('PUT', '/users/9/sensors', body: envelope(null));
    await openSensor(tester);
    await openUsers(tester);

    await tapAndSettle(tester, find.text('Ana Prueba'));
    await tapAndSettle(tester, find.text('Beto Prueba'));
    await tapAndSettle(tester, find.text('Guardar'));

    expect(sent(9), {
      'sensor_ids': [1, 2],
    });
    expect(sent(7), {
      'sensor_ids': [2],
    });
    expect(find.text('Asignación guardada.'), findsOneWidget);
  });

  testWidgets('si falla uno se detiene y muestra el motivo', (tester) async {
    harness.adapter.on(
      'PUT',
      '/users/9/sensors',
      status: 409,
      body: errorBody('No se puede asignar a un usuario inactivo.'),
    );
    await openSensor(tester);
    await openUsers(tester);

    await tapAndSettle(tester, find.text('Ana Prueba'));
    await tapAndSettle(tester, find.text('Beto Prueba'));
    await tapAndSettle(tester, find.text('Guardar'));

    expect(find.textContaining('usuario inactivo'), findsOneWidget);
    expect(harness.adapter.callsTo('PUT', '/users/7/sensors'), isEmpty);
  });

  testWidgets('sin permiso de asignar no ofrece la opción', (tester) async {
    await openSensor(tester, permissions: _read);

    expect(find.byWidgetPredicate((w) => w is PopupMenuButton), findsNothing);
  });

  testWidgets('al registrar muestra el último dato del servidor', (
    tester,
  ) async {
    harness.adapter.on(
      'GET',
      '/sensors/1/readings/latest',
      body: envelope({
        'value': 4.2,
        'recorded_at': '2026-11-24 10:00:00',
        'reading_source': 'manual',
        'user_name': 'Otra Persona',
      }),
    );
    await openSensor(tester);
    await tapAndSettle(tester, find.text('Registrar lectura'));

    expect(find.textContaining('Último registro: 4,2 °C'), findsOneWidget);
    expect(find.textContaining('Otra Persona'), findsOneWidget);
  });

  testWidgets('si no se puede consultar usa el de la lista', (tester) async {
    harness.adapter.on(
      'GET',
      '/sensors/1/readings/latest',
      status: 500,
      body: errorBody('Falla'),
    );
    await openSensor(tester);
    await tapAndSettle(tester, find.text('Registrar lectura'));

    expect(find.textContaining('Último registro: 9,5 °C'), findsOneWidget);
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openSensor(tester, tallScreen: false);
    await openUsers(tester);

    expect(tester.takeException(), isNull);
  });
}
