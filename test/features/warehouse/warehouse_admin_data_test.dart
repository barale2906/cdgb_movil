import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/core/utils/code_from_name.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_admin_repository.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/l10n/app_localizations_es.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

void main() {
  late FakeHttpAdapter adapter;
  late WarehouseAdminRepository repository;

  setUp(() async {
    adapter = FakeHttpAdapter();
    final container = ProviderContainer(
      retry: noAutoRetry,
      overrides: await baseOverrides(
        adapter: adapter,
        store: InMemoryTokenStore(),
        clock: TestClock(DateTime(2026, 11, 24)),
      ),
    );
    addTearDown(container.dispose);
    repository = container.read(warehouseAdminRepositoryProvider);
  });

  group('contratos', () {
    test('almacén, zona y ubicación por id', () async {
      adapter
        ..on(
          'GET',
          '/warehouses/1',
          body: fixture('warehouse/warehouse_response.json'),
        )
        ..on('GET', '/zones/10', body: fixture('warehouse/zone_response.json'))
        ..on(
          'GET',
          '/locations/100',
          body: fixture('warehouse/location_response.json'),
        );

      expect((await repository.warehouse(1)).address, 'Calle 1');
      final zone = await repository.zone(10);
      expect((zone.tempMin, zone.tempMax, zone.description), (2, 8, 'Neveras'));
      final location = await repository.location(100);
      expect(
        (location.zoneId, location.volumeCm3, location.maxWeightKg),
        (10, 500000, 200),
      );
    });

    test('el alta con zonas devuelve el almacén creado', () async {
      adapter.on(
        'POST',
        '/warehouses',
        status: 201,
        body: fixture('warehouse/warehouse_with_zones_response.json'),
      );

      final created = await repository.createWarehouse(
        const WarehouseDraft(name: 'Anexo'),
      );

      expect((created.id, created.site?.name), (3, 'Anexo'));
    });

    test('usuarios del almacén, con roles', () async {
      adapter.on(
        'GET',
        '/warehouses/1/users',
        body: fixture('warehouse/users_response.json'),
      );
      final users = await repository.users(1);
      expect(users.first.roles.single.name, 'jefe_almacen');
      expect(users.last.isActive, isFalse);
    });
  });

  group('escrituras', () {
    test('el almacén sin código deja que lo genere el servidor', () {
      expect(const WarehouseDraft(name: 'Bodega').toJson(), {
        'name': 'Bodega',
        'address': null,
        'description': null,
      });
      expect(
        const WarehouseDraft(name: 'Bodega', code: 'BC').toJson()['code'],
        'BC',
      );
      expect(
        const WarehouseDraft(name: 'Bodega', siteId: 2).toJson()['site_id'],
        2,
      );
    });

    test('el estado del almacén solo viaja al editarlo', () {
      expect(
        const WarehouseDraft(name: 'Bodega').toJson(),
        isNot(contains('is_active')),
      );
      expect(
        const WarehouseDraft(name: 'Bodega', isActive: false).toJson(),
        containsPair('is_active', false),
      );
    });

    test('zona y ubicación envían todos sus campos', () {
      expect(
        const ZoneDraft(
          warehouseId: 1,
          name: 'Zona',
          code: 'Z',
          type: 'cold',
          tempMin: 2,
        ).toJson(),
        containsPair('temp_max', null),
      );
      expect(
        const LocationDraft(zoneId: 10, name: 'E', code: 'E').toJson(),
        containsPair('zone_id', 10),
      );
    });

    test('un código repetido llega como conflicto con su mensaje', () async {
      adapter.on(
        'DELETE',
        '/zones/10',
        status: 409,
        body: errorBody('Zona no encontrada.'),
      );
      await expectLater(
        repository.deleteZone(10),
        throwsA(
          isA<BusinessRuleException>().having(
            (e) => e.message,
            'message',
            'Zona no encontrada.',
          ),
        ),
      );
    });
  });

  group('código a partir del nombre', () {
    test('sin tildes ni símbolos, en mayúsculas y con guiones', () {
      expect(codeFromName('Estantería Ñ-1 (frío)'), 'ESTANTERIA-N1-FRIO');
      expect(codeFromName('  dos   espacios '), 'DOS-ESPACIOS');
    });

    test('con un nombre sin letras ni números usa un comodín', () {
      expect(codeFromName('***'), 'COD');
    });

    test('respeta el largo máximo', () {
      expect(codeFromName('abcdef', maxLength: 3), 'ABC');
    });
  });

  group('validadores', () {
    final l10n = AppLocalizationsEs();

    test('obligatorio', () {
      expect(requiredText(l10n)('  '), isNotNull);
      expect(requiredText(l10n)('a'), isNull);
    });

    test('número opcional con límites y mínimo relacionado', () {
      final validate = optionalNumber(
        l10n,
        min: 0,
        max: 100,
        atLeast: () => '50',
      );
      expect(validate(''), isNull);
      expect(validate('60,5'), isNull);
      expect(validate('abc'), l10n.validationNumber);
      expect(validate('-1'), l10n.validationMin('0'));
      expect(validate('101'), l10n.validationMax('100'));
      expect(validate('40'), l10n.validationMaxBelowMin);
    });

    test('texto en blanco es nulo', () {
      expect(blankToNull('  '), isNull);
      expect(blankToNull(' a '), 'a');
    });
  });
}
