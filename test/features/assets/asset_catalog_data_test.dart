import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/features/assets/data/asset.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalog_drafts.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalog_repository.dart';
import 'package:sga_bojanini/features/assets/data/asset_enums.dart';
import 'package:sga_bojanini/features/assets/data/asset_export_repository.dart';
import 'package:sga_bojanini/features/assets/data/assets_repository.dart';
import 'package:sga_bojanini/features/assets/data/maintenance_repository.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

void main() {
  late FakeHttpAdapter adapter;
  late AssetCatalogRepository catalogs;
  late AssetExportRepository export;

  setUp(() async {
    adapter = FakeHttpAdapter();
    final container = ProviderContainer(
      retry: noAutoRetry,
      overrides: await baseOverrides(
        adapter: adapter,
        store: InMemoryTokenStore(),
        clock: TestClock(DateTime(2026, 12, 3)),
      ),
    );
    addTearDown(container.dispose);
    catalogs = container.read(assetCatalogRepositoryProvider);
    export = container.read(assetExportRepositoryProvider);
  });

  test('categorías: tipo, descripción y estado', () async {
    adapter.on(
      'GET',
      '/assets/categories',
      body: fixture('assets/categories_response.json'),
    );

    final active = await catalogs.categories(search: ' bio ');
    await catalogs.categories(activeOnly: false);

    expect(active.first.assetType, AssetType.biomedical);
    expect(active.first.description, 'Equipos de prueba');
    expect(active.last.isActive, isFalse);
    final calls = adapter.callsTo('GET', '/assets/categories').toList();
    expect(calls.first.queryParameters, {'search': 'bio', 'is_active': 1});
    expect(calls.last.queryParameters, isEmpty);
  });

  test('sedes: dirección y sitios con sus activos', () async {
    adapter.on(
      'GET',
      '/assets/sites',
      body: fixture('assets/sites_response.json'),
    );

    final sites = await catalogs.sites(activeOnly: false);

    expect(sites.first.address, 'Calle de prueba 1');
    expect(sites.first.places.first.assetsCount, 2);
    expect(sites.first.places.last.isActive, isFalse);
    expect(sites.last.places, isEmpty);
  });

  test('crear y editar envían todos los datos a su ruta', () async {
    adapter
      ..on('POST', '/assets/categories', status: 201, body: envelope(null))
      ..on('PUT', '/assets/sites/1', body: envelope(null))
      ..on('POST', '/assets/places', status: 201, body: envelope(null));

    await catalogs.saveCategory(
      const CategoryDraft(
        code: 'LAB',
        name: 'Laboratorio',
        assetType: AssetType.computing,
        isActive: true,
      ),
    );
    await catalogs.saveSite(
      const SiteDraft(name: 'Principal', isActive: false),
      id: 1,
    );
    await catalogs.savePlace(
      const PlaceDraft(siteId: 1, name: 'Sala', isActive: true),
    );

    expect(adapter.requests.map((r) => r.data), [
      {
        'code': 'LAB',
        'name': 'Laboratorio',
        'asset_type': 'computing',
        'description': null,
        'is_active': true,
      },
      {'name': 'Principal', 'address': null, 'is_active': false},
      {'site_id': 1, 'name': 'Sala', 'is_active': true},
    ]);
  });

  test('las exportaciones usan los filtros de la lista', () async {
    adapter
      ..onBytes('GET', '/assets/labels', [1, 2])
      ..onBytes('GET', '/assets/reports/inventory', [1])
      ..onBytes('GET', '/assets/reports/maintenance-schedule', [1]);

    expect(await export.label(7), [1, 2]);
    await export.labels(const AssetQuery(siteId: 3));
    await export.inventory(const AssetQuery(search: 'monitor'));
    await export.maintenanceSchedule(const MaintenanceQuery(overdue: true));

    expect(adapter.requests.map((r) => r.queryParameters), [
      {'ids': '7'},
      {'site_id': 3},
      {'search': 'monitor'},
      {'overdue': true},
    ]);
  });

  test('el motivo de una descarga rechazada llega en el mensaje', () async {
    adapter.onBytes(
      'GET',
      '/assets/labels',
      utf8.encode(jsonEncode(errorBody('No hay activos para imprimir.'))),
      status: 404,
    );

    await expectLater(
      export.labels(const AssetQuery()),
      throwsA(
        isA<NotFoundException>().having(
          (e) => e.message,
          'mensaje',
          'No hay activos para imprimir.',
        ),
      ),
    );
  });

  test('una categoría de los filtros conserva su tipo', () {
    final filters = fixture('assets/filters_response.json')['data'] as Map;
    final first = (filters['categories'] as List).first as Map<String, dynamic>;

    expect(AssetCategory.fromJson(first).assetType, AssetType.biomedical);
  });
}
