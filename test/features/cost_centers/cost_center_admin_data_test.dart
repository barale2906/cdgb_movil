import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/catalog/cost_center_providers.dart';
import 'package:sga_bojanini/core/clinical/clinical_template.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_admin_repository.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_drafts.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_centers_repository.dart';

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
    container.listen(costCenterActionsProvider, (_, _) {});
  });

  CostCenterAdminRepository repository() =>
      container.read(costCenterAdminRepositoryProvider);

  Object? sent(String method, String path) =>
      adapter.callsTo(method, path).single.data;

  test('plantilla: servicio, contenido y estado', () {
    final templates =
        (fixture('cost_centers/templates_response.json')['data'] as List)
            .map((e) => ClinicalTemplate.fromJson(e as Json))
            .toList();

    expect(templates.first.medicalServiceName, 'Curaciones simples');
    expect(templates.first.content, contains('<strong>'));
    expect(templates.last.isActive, isFalse);
  });

  test('un centro nuevo se crea y uno existente se reemplaza', () async {
    adapter
      ..on('POST', '/cost-centers', status: 201, body: envelope(null))
      ..on('PUT', '/cost-centers/2', body: envelope(null));
    const draft = CostCenterDraft(
      code: 'PAC',
      name: 'Pacientes',
      isExternal: true,
      isActive: false,
    );

    await repository().saveCenter(draft);
    await repository().saveCenter(draft, id: 2);

    const body = {
      'code': 'PAC',
      'name': 'Pacientes',
      'type': 'external',
      'description': null,
      'is_active': false,
    };
    expect(sent('POST', '/cost-centers'), body);
    expect(sent('PUT', '/cost-centers/2'), body);
  });

  test('el tipo del servicio sale de si tiene servicio padre', () {
    const service = ServiceDraft(code: 'URG', name: 'Urgencias');
    const procedure = ServiceDraft(code: 'CUR', name: 'Curación', parentId: 1);

    expect(service.toJson(), containsPair('type', 'service'));
    expect(procedure.toJson(), containsPair('type', 'procedure'));
    expect(procedure.toJson(), containsPair('parent_id', 1));
  });

  test('una plantilla nueva lleva el servicio; al editar, el estado', () {
    const create = TemplateDraft(serviceId: 3, title: 't', content: 'c');
    const update = TemplateDraft(title: 't', content: 'c', isActive: false);

    expect(create.toJson(), {
      'medical_service_id': 3,
      'title': 't',
      'content': 'c',
    });
    expect(update.toJson(), {
      'title': 't',
      'content': 'c',
      'is_active': false,
    });
  });

  test('tarifas y bajas van a sus rutas', () async {
    adapter
      ..on('PUT', '/procedures/3/prices/8', body: envelope(null))
      ..on('DELETE', '/procedures/3/prices/8', body: envelope(null))
      ..on('DELETE', '/cost-centers/1', body: envelope(null))
      ..on('DELETE', '/medical-services/5', body: envelope(null))
      ..on('DELETE', '/clinical-templates/2', body: envelope(null));

    await repository().savePrice(
      3,
      const PriceDraft(unitPrice: 10, effectiveFrom: '2026-01-01'),
      id: 8,
    );
    await repository().deletePrice(3, 8);
    await repository().deleteCenter(1);
    await repository().deleteService(5);
    await repository().deleteTemplate(2);

    expect(sent('PUT', '/procedures/3/prices/8'), {
      'unit_price': 10.0,
      'effective_from': '2026-01-01',
      'effective_to': null,
      'notes': null,
      'is_active': true,
    });
    expect(adapter.callsTo('DELETE', '/clinical-templates/2'), hasLength(1));
  });

  test('para administrar se piden también los inactivos', () async {
    adapter
      ..on(
        'GET',
        '/cost-centers',
        body: fixture('cost_centers/cost_centers_response.json'),
      )
      ..on(
        'GET',
        '/medical-services/tree',
        body: fixture('cost_centers/service_tree_response.json'),
      );

    await container.read(costCenterRepositoryProvider).list(activeOnly: false);
    await container
        .read(serviceCatalogRepositoryProvider)
        .tree(activeOnly: false);

    expect(
      adapter.callsTo('GET', '/cost-centers').single.queryParameters,
      isEmpty,
    );
    expect(
      adapter.callsTo('GET', '/medical-services/tree').single.queryParameters,
      isEmpty,
    );
  });

  test('un rechazo del servidor queda como error y no se repite', () async {
    adapter.on(
      'DELETE',
      '/cost-centers/1',
      status: 409,
      body: errorBody('Tiene movimientos de inventario.'),
    );

    final done = await container
        .read(costCenterActionsProvider.notifier)
        .write((repository) => repository.deleteCenter(1));

    expect(done, isFalse);
    expect(
      container.read(costCenterActionsProvider).error,
      isA<BusinessRuleException>(),
    );
    expect(adapter.callsTo('DELETE', '/cost-centers/1'), hasLength(1));
  });
}
