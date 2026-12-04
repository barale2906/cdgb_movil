import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_admin_repository.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_type_labels.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

void main() {
  late FakeHttpAdapter adapter;
  late SupplierAdminRepository repository;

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
    repository = container.read(supplierAdminRepositoryProvider);
  });

  test('las variantes traen el producto y las condiciones', () async {
    adapter.on(
      'GET',
      '/suppliers/1/variants',
      body: fixture('catalog/supplier_variants_response.json'),
    );

    final item = (await repository.variants(1)).single;

    expect(item.generic?.name, 'Gasa estéril 10x10');
    expect(
      (
        item.pivot.supplierSku,
        item.pivot.productPresentationId,
        item.pivot.leadTimeDays,
        item.pivot.unitPrice,
        item.pivot.isPreferred,
      ),
      ('REF-9', 20, 3, 12500, true),
    );
  });

  test('vaciar la referencia y la presentación envía nulos', () {
    final json = const SupplierTermsDraft(unitPrice: 10).toJson();

    expect(json, containsPair('supplier_sku', null));
    expect(json, containsPair('product_presentation_id', null));
  });

  test('un tipo desconocido se trata como «ambos»', () {
    expect(supplierTypeOf('expense'), SupplierType.expense);
    expect(supplierTypeOf('otro'), SupplierType.both);
    expect(supplierTypeOf(null), SupplierType.both);
  });

  test('asignar y quitar una categoría informan cuántas variantes', () async {
    adapter
      ..on(
        'POST',
        '/suppliers/1/variants/by-category',
        body: envelope({'assigned': 4, 'skipped': 1, 'category': 'Insumos'}),
      )
      ..on(
        'DELETE',
        '/suppliers/1/variants/by-category',
        body: envelope({'removed': 5, 'category': 'Insumos'}),
      );

    final result = await repository.assignCategory(
      1,
      3,
      const SupplierTermsDraft(leadTimeDays: 2),
    );
    final removed = await repository.removeCategory(1, 3);

    expect(result, (assigned: 4, skipped: 1));
    expect(removed, 5);
    expect(adapter.requests.first.data, {
      'category_id': 3,
      'lead_time_days': 2,
      'unit_price': 0.0,
      'is_preferred': false,
    });
    expect(adapter.requests.last.data, {'category_id': 3});
  });
}
