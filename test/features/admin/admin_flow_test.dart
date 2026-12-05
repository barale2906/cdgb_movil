import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _read = ['usuarios.ver', 'roles.ver'];
const List<String> _all = [
  ..._read,
  'usuarios.crear',
  'usuarios.editar',
  'usuarios.eliminar',
  'roles.crear',
  'roles.editar',
  'roles.eliminar',
  'almacenes.asignar',
  'almacenes.ver',
  'sensores.asignar',
  'sensores.ver',
];

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> openAdmin(
    WidgetTester tester, {
    List<String> permissions = _all,
    bool tallScreen = true,
  }) async {
    if (tallScreen) useTallScreen(tester);
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_admin_response.json',
      )
      ..storeSession();
    final users = fixture('admin/users_response.json');
    harness.adapter
      ..on('GET', '/users', body: users)
      ..on('GET', '/users/7', body: envelope((users['data'] as List).first))
      ..on('GET', '/roles', body: fixture('admin/roles_admin_response.json'))
      ..on(
        'GET',
        '/permissions',
        body: fixture('admin/permissions_response.json'),
      )
      ..on(
        'GET',
        '/warehouses',
        body: envelope([
          {'id': 1, 'name': 'Farmacia', 'code': 'FAR'},
          {'id': 2, 'name': 'Bodega', 'code': 'BOD'},
        ]),
      )
      ..on(
        'GET',
        '/users/7/warehouses',
        body: envelope([
          {'id': 1, 'name': 'Farmacia', 'code': 'FAR'},
          {'id': 99, 'name': 'No visible', 'code': 'OCU'},
        ]),
      );
    await harness.pump(tester);
    await tester.tap(find.text('Administración').last);
    await AppHarness.settle(tester);
  }

  Future<void> choose(WidgetTester tester, String record, String option) async {
    await tapAndSettle(tester, find.byTooltip('Opciones de $record'));
    await tapAndSettle(tester, find.text(option).last);
  }

  Future<void> openTab(WidgetTester tester, String tab) =>
      tapAndSettle(tester, find.widgetWithText(Tab, tab));

  Map<String, dynamic> sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data as Map<String, dynamic>;

  testWidgets('solo con lectura no ofrece ninguna escritura', (tester) async {
    await openAdmin(tester, permissions: _read);
    expect(find.text('Ana Prueba'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byTooltip('Opciones de Ana Prueba'), findsNothing);

    await openTab(tester, 'Roles');
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byTooltip('Opciones de Jefe almacen'), findsNothing);
  });

  group('usuarios', () {
    /// Respuesta del alta: el usuario recién creado, con id 12.
    void stubCreation() {
      final first =
          (fixture('admin/users_response.json')['data'] as List).first
              as Map<String, dynamic>;
      harness.adapter.on(
        'POST',
        '/users',
        status: 201,
        body: envelope({...first, 'id': 12}),
      );
    }

    Future<void> fillNewUser(WidgetTester tester) async {
      await tapAndSettle(tester, find.text('Nuevo usuario'));
      await enterField(tester, 'Nombre', 'Carla');
      await enterField(tester, 'Correo', 'carla@example.test');
      await enterField(tester, 'Contraseña', 'Temporal123');
    }

    testWidgets('crea un usuario y le asigna los almacenes elegidos', (
      tester,
    ) async {
      stubCreation();
      harness.adapter.on('PUT', '/users/12/warehouses', body: envelope(null));
      await openAdmin(tester);
      await fillNewUser(tester);
      await tapAndSettle(tester, find.text('Bodega'));
      await tapAndSettle(tester, find.text('Farmacia'));
      await tapAndSettle(tester, find.text('Crear usuario'));

      expect(sent('PUT', '/users/12/warehouses'), {
        'warehouse_ids': [1, 2],
      });
      expect(
        find.text('Usuario creado con sus almacenes asignados.'),
        findsOneWidget,
      );
    });

    testWidgets('si falla la asignación avisa y no repite el alta', (
      tester,
    ) async {
      stubCreation();
      harness.adapter.on(
        'PUT',
        '/users/12/warehouses',
        status: 500,
        body: {'success': false, 'message': 'Error'},
      );
      await openAdmin(tester);
      await fillNewUser(tester);
      await tapAndSettle(tester, find.text('Bodega'));
      await tapAndSettle(tester, find.text('Crear usuario'));

      expect(
        find.textContaining('no se pudo confirmar la asignación'),
        findsOneWidget,
      );
      expect(find.text('Crear usuario'), findsNothing);
      expect(harness.adapter.callsTo('POST', '/users'), hasLength(1));
    });

    testWidgets('sin permiso de asignar no ofrece almacenes al crear', (
      tester,
    ) async {
      await openAdmin(
        tester,
        permissions: [..._read, 'usuarios.crear', 'almacenes.ver'],
      );
      await tapAndSettle(tester, find.text('Nuevo usuario'));

      expect(find.text('Crear usuario'), findsOneWidget);
      expect(find.text('Almacenes (opcional)'), findsNothing);
    });

    testWidgets('el superadministrador no elige almacenes', (tester) async {
      stubCreation();
      await openAdmin(tester);
      await fillNewUser(tester);
      await tapAndSettle(tester, find.text('Bodega'));
      await tapAndSettle(tester, find.text('Super administrador'));

      expect(find.text('Bodega'), findsNothing);
      expect(
        find.textContaining('acceso a todos los almacenes'),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.text('Crear usuario'));
      expect(harness.adapter.callsTo('PUT', '/users/12/warehouses'), isEmpty);
    });

    testWidgets('crea un usuario con sus roles', (tester) async {
      stubCreation();
      await openAdmin(tester);
      await tapAndSettle(tester, find.text('Nuevo usuario'));
      expect(find.text('Almacenes (opcional)'), findsOneWidget);
      await tapAndSettle(tester, find.text('Crear usuario'));
      expect(find.text('Este campo es obligatorio.'), findsNWidgets(3));

      await enterField(tester, 'Nombre', 'Carla');
      await enterField(tester, 'Correo', 'carla@example.test');
      await enterField(tester, 'Contraseña', 'corta');
      await tapAndSettle(tester, find.text('Crear usuario'));
      expect(find.text('Use al menos 8 caracteres.'), findsOneWidget);

      await enterField(tester, 'Contraseña', 'Temporal123');
      await tapAndSettle(tester, find.text('Jefe almacen'));
      await tapAndSettle(tester, find.text('Crear usuario'));

      expect(sent('POST', '/users'), {
        'name': 'Carla',
        'email': 'carla@example.test',
        'phone': null,
        'is_active': true,
        'password': 'Temporal123',
        'role_ids': [2],
      });
      expect(harness.adapter.callsTo('PUT', '/users/12/warehouses'), isEmpty);
      expect(
        find.textContaining('Puede asignar sus almacenes'),
        findsOneWidget,
      );
    });

    testWidgets('al editar conserva la contraseña y exige un rol', (
      tester,
    ) async {
      harness.adapter.on('PUT', '/users/7', body: envelope(null));
      await openAdmin(tester);
      await choose(tester, 'Ana Prueba', 'Editar');
      await tapAndSettle(tester, find.text('Jefe almacen'));
      await tapAndSettle(tester, find.text('Guardar'));
      expect(find.textContaining('Elija al menos un rol'), findsOneWidget);

      await tapAndSettle(tester, find.text('Jefe almacen'));
      await tapAndSettle(tester, find.text('Usuario activo'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/users/7'), {
        'name': 'Ana Prueba',
        'email': 'ana@example.test',
        'phone': '3000000001',
        'is_active': false,
        'role_ids': [2],
      });
    });

    testWidgets('elimina un usuario', (tester) async {
      harness.adapter.on('DELETE', '/users/7', body: envelope(null));
      await openAdmin(tester);
      await choose(tester, 'Ana Prueba', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar usuario').last);

      expect(find.text('Usuario eliminado.'), findsOneWidget);
    });

    testWidgets('al asignar almacenes conserva los que no ve', (tester) async {
      harness.adapter.on('PUT', '/users/7/warehouses', body: envelope(null));
      await openAdmin(tester);
      await choose(tester, 'Ana Prueba', 'Almacenes asignados');
      await tapAndSettle(tester, find.text('Bodega'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/users/7/warehouses'), {
        'warehouse_ids': [1, 2, 99],
      });
      expect(find.text('Asignación guardada.'), findsOneWidget);
    });

    testWidgets('filtra por inactivos', (tester) async {
      await openAdmin(tester);
      await tapAndSettle(tester, find.text('Inactivos'));

      expect(
        harness.adapter.callsTo('GET', '/users').last.queryParameters,
        containsPair('is_active', 0),
      );
    });
  });

  group('roles', () {
    testWidgets('crea un rol marcando un módulo completo', (tester) async {
      harness.adapter.on('POST', '/roles', status: 201, body: envelope(null));
      await openAdmin(tester);
      await openTab(tester, 'Roles');
      await tapAndSettle(tester, find.text('Nuevo rol'));
      await enterField(tester, 'Nombre del rol', 'revisor');
      await tapAndSettle(tester, find.byType(Checkbox).first);
      await tapAndSettle(tester, find.text('Productos'));
      await tapAndSettle(tester, find.text('Códigos de barras'));
      await tapAndSettle(tester, find.text('Crear rol'));

      expect(sent('POST', '/roles'), {
        'name': 'revisor',
        'permission_ids': [1, 2, 25],
      });
    });

    testWidgets('al editar conserva los permisos', (tester) async {
      harness.adapter.on('PUT', '/roles/2', body: envelope(null));
      await openAdmin(tester);
      await openTab(tester, 'Roles');
      await tapAndSettle(tester, find.text('Jefe almacen'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/roles/2'), {
        'name': 'jefe_almacen',
        'permission_ids': [21],
      });
    });

    testWidgets('el super administrador no se elimina', (tester) async {
      await openAdmin(tester);
      await openTab(tester, 'Roles');
      await tapAndSettle(
        tester,
        find.byTooltip('Opciones de Super administrador'),
      );

      expect(find.text('Eliminar'), findsNothing);
    });

    testWidgets('si no se puede eliminar, explica por qué', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/roles/2',
        status: 409,
        body: errorBody('No se puede eliminar un rol que tiene usuarios.'),
      );
      await openAdmin(tester);
      await openTab(tester, 'Roles');
      await choose(tester, 'Jefe almacen', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar rol').last);

      expect(find.textContaining('tiene usuarios'), findsOneWidget);
    });
  });

  testWidgets('los aprobadores se listan aparte', (tester) async {
    await openAdmin(tester);
    await openTab(tester, 'Aprobadores');

    expect(find.text('Ana Prueba'), findsOneWidget);
    expect(find.text('Beto Prueba'), findsNothing);
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openAdmin(tester, tallScreen: false);
    await openTab(tester, 'Roles');

    expect(tester.takeException(), isNull);
  });
}
