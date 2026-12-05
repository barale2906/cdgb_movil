import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/auth/auth_user.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/core/users/user_drafts.dart';
import 'package:sga_bojanini/core/users/user_repository.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/features/admin/data/role_admin_repository.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

void main() {
  late FakeHttpAdapter adapter;
  late ProviderContainer container;

  setUp(() async {
    adapter = FakeHttpAdapter();
    container = ProviderContainer(
      retry: noAutoRetry,
      overrides: await baseOverrides(
        adapter: adapter,
        store: InMemoryTokenStore(),
        clock: TestClock(DateTime(2026, 12, 3)),
      ),
    );
    addTearDown(container.dispose);
    container.listen(adminActionsProvider, (_, _) {});
  });

  UserRepository users() => container.read(userRepositoryProvider);

  test('usuario: roles, permisos y estado', () {
    final list = (fixture('admin/users_response.json')['data'] as List)
        .map((e) => AuthUser.fromJson(e as Json))
        .toList();

    expect(list.first.roles.single.name, 'jefe_almacen');
    expect(list.first.permissions, [discountApproverPermission]);
    expect(list.last.isActive, isFalse);
  });

  test('permisos agrupados por módulo', () async {
    adapter.on(
      'GET',
      '/permissions',
      body: fixture('admin/permissions_response.json'),
    );

    final groups = await container
        .read(roleAdminRepositoryProvider)
        .permissions();

    expect(groups.keys, ['usuarios', 'generic-products']);
    expect(groups['generic-products']!.last.action, 'barcode');
  });

  test('la lista filtra por texto y estado', () async {
    adapter.on('GET', '/users', body: fixture('admin/users_response.json'));

    await users().page(const UsersQuery(search: 'ana', isActive: false));
    await users().page(const UsersQuery());

    final calls = adapter.callsTo('GET', '/users').toList();
    expect(calls.first.queryParameters, {
      'search': 'ana',
      'is_active': 0,
      'page': 1,
      'per_page': 25,
    });
    expect(calls.last.queryParameters, {'page': 1, 'per_page': 25});
  });

  test('el alta devuelve el usuario creado', () async {
    final first = (fixture('admin/users_response.json')['data'] as List).first;
    adapter.on('POST', '/users', status: 201, body: envelope(first as Json));

    final created = await users().create(
      const UserDraft(name: 'n', email: 'e@x.co', isActive: true),
    );

    expect(created.id, 7);
  });

  test('sin contraseña ni roles nuevos no se envían', () {
    const draft = UserDraft(name: 'n', email: 'e@x.co', isActive: false);

    expect(draft.toJson(), {
      'name': 'n',
      'email': 'e@x.co',
      'phone': null,
      'is_active': false,
    });
  });

  test('los aprobadores salen de todas las páginas', () async {
    final body = fixture('admin/users_response.json');
    adapter
      ..on(
        'GET',
        '/users',
        body: {
          ...body,
          'meta': {
            'current_page': 1,
            'last_page': 2,
            'per_page': 100,
            'total': 3,
          },
        },
      )
      ..on(
        'GET',
        '/users',
        body: {
          ...body,
          'data': <Object>[],
          'meta': {
            'current_page': 2,
            'last_page': 2,
            'per_page': 100,
            'total': 3,
          },
        },
      );
    final sub = container.listen(discountApproversProvider, (_, _) {});
    addTearDown(sub.close);

    final approvers = await container.read(discountApproversProvider.future);

    expect(approvers.map((u) => u.name), ['Ana Prueba']);
    expect(adapter.callsTo('GET', '/users'), hasLength(2));
  });

  test('asignar reemplaza el conjunto en la ruta de cada recurso', () async {
    adapter
      ..on('PUT', '/users/7/warehouses', body: envelope(null))
      ..on('PUT', '/users/7/sensors', body: envelope(null));

    await users().assign(7, AssignmentKind.warehouses, [1, 2]);
    await users().assign(7, AssignmentKind.sensors, []);

    expect(adapter.callsTo('PUT', '/users/7/warehouses').single.data, {
      'warehouse_ids': [1, 2],
    });
    expect(adapter.callsTo('PUT', '/users/7/sensors').single.data, {
      'sensor_ids': <int>[],
    });
  });
}
