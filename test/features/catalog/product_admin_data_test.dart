import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_repository.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/features/catalog/data/product_admin_repository.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';

import '../../helpers/catalog_stubs.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

void main() {
  late FakeHttpAdapter adapter;
  late ProviderContainer container;
  late ProductAdminRepository repository;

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
    repository = container.read(productAdminRepositoryProvider);
  });

  const draft = ProductDraft(
    type: ProductType.simple,
    name: 'Guante',
    categoryId: 1,
    baseUnitId: 7,
  );

  test('el detalle trae medidas, vida útil y la receta', () async {
    adapter.on(
      'GET',
      '/generic-products/5',
      body: fixture('catalog/product_detail_response.json'),
    );

    final product = await container.read(productRepositoryProvider).product(5);

    expect((product.volumeCm3, product.weightKg), (12.5, 0.05));
    expect(product.variants.single.usefulLife, '5 años');
    expect(product.classification?.hasSanitaryRegistration, isTrue);
    final line = KitLine.from(product.components.single);
    expect((line.componentId, line.name, line.quantity), (9, 'Esparadrapo', 2));
  });

  test('con inactivos no filtra por estado', () async {
    adapter.on(
      'GET',
      '/generic-products',
      body: fixture('catalog/products_list_response.json'),
    );

    await container.read(productRepositoryProvider).products(activeOnly: false);

    expect(
      adapter.callsTo('GET', '/generic-products').single.queryParameters,
      isEmpty,
    );
  });

  test('un producto nuevo no envía estado ni receta si es simple', () {
    final json = draft.toJson();

    expect(json, containsPair('product_type', 'simple'));
    expect(json, containsPair('min_stock', 0));
    expect(json, isNot(contains('is_active')));
    expect(json, isNot(contains('components')));
  });

  test('la receta viaja en orden, conservando las notas', () {
    const kit = ProductDraft(
      type: ProductType.kit,
      name: 'Kit',
      categoryId: 1,
      baseUnitId: 7,
      components: [
        KitLine(componentId: 9, name: 'A', quantity: 2, notes: 'estéril'),
        KitLine(componentId: 6, name: 'B', quantity: 1),
      ],
    );

    expect(kit.toJson()['components'], [
      {
        'component_generic_id': 9,
        'quantity_per_kit': 2,
        'sort_order': 0,
        'notes': 'estéril',
      },
      {
        'component_generic_id': 6,
        'quantity_per_kit': 1,
        'sort_order': 1,
        'notes': null,
      },
    ]);
  });

  test('el vencimiento viaja como AAAA-MM-DD', () {
    final json = RegistrationDraft(
      number: 'INVIMA 1',
      expiryDate: DateTime(2027, 5, 9),
      isActive: false,
    ).toJson();

    expect(json['expiry_date'], '2027-05-09');
  });

  test('crear devuelve el id nuevo y editar conserva el suyo', () async {
    adapter
      ..on('POST', '/generic-products', status: 201, body: envelope({'id': 41}))
      ..on('PUT', '/generic-products/5', body: simpleProductBody());

    expect(await repository.saveProduct(draft), 41);
    expect(await repository.saveProduct(draft, id: 5), 5);
  });
}
