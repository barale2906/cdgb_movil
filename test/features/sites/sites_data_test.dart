import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/core/sites/site_repository.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

void main() {
  late FakeHttpAdapter adapter;
  late SiteRepository sites;

  setUp(() async {
    adapter = FakeHttpAdapter();
    final container = ProviderContainer(
      retry: noAutoRetry,
      overrides: await baseOverrides(
        adapter: adapter,
        store: InMemoryTokenStore(),
        clock: TestClock(DateTime(2026, 12, 5)),
      ),
    );
    addTearDown(container.dispose);
    sites = container.read(siteRepositoryProvider);
  });

  test('lista con dirección, sitios y búsqueda', () async {
    adapter.on('GET', '/sites', body: fixture('sites/sites_response.json'));

    final all = await sites.list(search: ' prin ', activeOnly: false);
    await sites.list();

    expect(all.first.address, 'Calle de prueba 1');
    expect(all.first.places.first.assetsCount, 2);
    expect(all.first.places.last.isActive, isFalse);
    expect(all.last.places, isEmpty);
    final calls = adapter.callsTo('GET', '/sites').toList();
    expect(calls.first.queryParameters, {'search': 'prin'});
    expect(calls.last.queryParameters, {'is_active': 1});
  });

  test('crear devuelve el id; editar envía todos los datos', () async {
    adapter
      ..on('POST', '/sites', status: 201, body: envelope({'id': 9}))
      ..on('PUT', '/sites/1', body: envelope(null));

    final created = await sites.save(
      const SiteDraft(name: 'Norte', isActive: true),
    );
    await sites.save(
      const SiteDraft(name: 'Principal', address: 'Calle 2', isActive: false),
      id: 1,
    );

    expect(created, 9);
    expect(adapter.requests.map((r) => r.data), [
      {'name': 'Norte', 'address': null, 'is_active': true},
      {'name': 'Principal', 'address': 'Calle 2', 'is_active': false},
    ]);
  });

  test('si tiene registros, el motivo llega en el mensaje', () async {
    adapter.on(
      'DELETE',
      '/sites/1',
      status: 409,
      body: errorBody('No se puede eliminar la sede: tiene almacenes.'),
    );

    await expectLater(
      sites.delete(1),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'mensaje',
          'No se puede eliminar la sede: tiene almacenes.',
        ),
      ),
    );
  });
}
