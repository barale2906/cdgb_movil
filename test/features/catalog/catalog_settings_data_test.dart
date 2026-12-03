import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings_repository.dart';
import 'package:sga_bojanini/features/catalog/presentation/category_tree.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

void main() {
  late FakeHttpAdapter adapter;
  late CatalogSettingsRepository repository;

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
    repository = container.read(catalogSettingsRepositoryProvider);
  });

  void stubList(String path, String name) =>
      adapter.on('GET', path, body: fixture('catalog/$name.json'));

  group('contratos', () {
    test('categorías con su categoría superior y estado', () async {
      stubList('/categories', 'categories_response');

      final categories = await repository.categories();

      expect(categories, hasLength(4));
      expect(
        (categories[1].parentId, categories[1].code, categories[1].isActive),
        (1, 'JER', false),
      );
    });

    test('unidades de medida', () async {
      stubList('/units-of-measure', 'units_response');

      final unit = (await repository.units()).first;

      expect(
        (unit.abbreviation, unit.isBase, unit.isActive),
        ('UND', true, true),
      );
    });

    test('clasificaciones con los datos que piden', () async {
      stubList('/product-classifications', 'classifications_response');

      final classification = (await repository.classifications()).single;

      expect(classification.flags, {
        ClassificationFlag.sanitaryRegistration,
        ClassificationFlag.concentration,
        ClassificationFlag.pharmaFields,
        ClassificationFlag.labBrand,
      });
    });

    test('la búsqueda viaja solo si hay texto', () async {
      stubList('/categories', 'categories_response');

      await repository.categories();
      await repository.categories(search: 'jer');

      final calls = adapter.callsTo('GET', '/categories');
      expect(calls.first.queryParameters, isEmpty);
      expect(calls.last.queryParameters, {'search': 'jer'});
    });
  });

  group('escrituras', () {
    test('el estado solo viaja al editar', () {
      expect(
        const CategoryDraft(name: 'A', code: 'A').toJson(),
        isNot(contains('is_active')),
      );
      expect(
        const UnitDraft(name: 'A', abbreviation: 'a', isActive: false).toJson(),
        containsPair('is_active', false),
      );
    });

    test('la clasificación envía todos sus datos, marcados o no', () {
      final json = const ClassificationDraft(
        name: 'A',
        code: 'A',
        flags: {ClassificationFlag.riskLevel},
      ).toJson();

      expect(json['has_risk_level'], true);
      expect(json['has_lab_brand'], false);
    });

    test('un registro en uso llega con el motivo del servidor', () async {
      adapter.on(
        'DELETE',
        '/categories/1',
        status: 409,
        body: errorBody('La usan 2 productos.'),
      );

      await expectLater(
        repository.delete(CatalogKind.categories, 1),
        throwsA(
          isA<BusinessRuleException>().having(
            (e) => e.message,
            'message',
            'La usan 2 productos.',
          ),
        ),
      );
    });
  });

  test('una categoría no puede colgar de sí misma ni de sus hijas', () async {
    stubList('/categories', 'categories_response');
    final all = await repository.categories();

    expect(possibleParents(all, 1).map((c) => c.id), [4]);
    expect(possibleParents(all, 3).map((c) => c.id), [1, 2, 4]);
    expect(possibleParents(all, null), hasLength(4));
  });
}
