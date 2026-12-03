import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/core/warehouse/zone_repository.dart';
import 'package:sga_bojanini/features/monitoring/application/sensor_filter.dart';
import 'package:sga_bojanini/features/monitoring/data/control_chart.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_repository.dart';
import 'package:sga_bojanini/features/monitoring/data/sensor_requests.dart';

import '../../helpers/fake_file_picker.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

const _draft = SensorDraft(
  zoneId: 10,
  name: '  Nevera 2 ',
  type: SensorType.temperature,
  unit: '°C',
);

CalibrationDraft _certificate() => CalibrationDraft(
  file: fakeFile('cert.pdf'),
  expiresAt: DateTime(2027, 11, 24),
  calibratedAt: DateTime(2026, 11, 5),
  certificateNumber: ' CAL-9 ',
);

List<Sensor> _sensors() => [
  for (final e
      in fixture('monitoring/sensors_response.json')['data'] as List<dynamic>)
    Sensor.fromJson(e as Json),
];

Map<String, String> _fields(Object? data) =>
    Map.fromEntries((data! as FormData).fields);

void main() {
  group('cuerpos de escritura', () {
    test('al crear no se envía código ni estado', () {
      expect(_draft.toJson(), {
        'zone_id': 10,
        'name': 'Nevera 2',
        'type': 'temperature',
        'unit': '°C',
      });
    });

    test('al editar se conserva el código y se envía el estado', () {
      const draft = SensorDraft(
        zoneId: 10,
        name: 'Nevera',
        type: SensorType.humidity,
        unit: '%',
        code: 'T-01',
        isActive: false,
      );
      expect(draft.toJson(), containsPair('code', 'T-01'));
      expect(draft.toJson(), containsPair('is_active', false));
    });

    test('el certificado omite los campos vacíos y admite prefijo', () {
      expect(_certificate().toFields('certificate_'), {
        'certificate_expires_at': '2027-11-24',
        'certificate_calibrated_at': '2026-11-05',
        'certificate_certificate_number': 'CAL-9',
      });
    });
  });

  group('contratos', () {
    test('zonas con límites como número o texto', () {
      final zones = [
        for (final e
            in fixture('monitoring/zones_response.json')['data']
                as List<dynamic>)
          Zone.fromJson(e as Json),
      ];
      expect(zones.first.warehouseId, 1);
      expect(zones.first.tempMax, 8);
      expect(zones.last.isActive, isFalse);
    });

    test('control estadístico', () {
      final chart = ControlChart.fromJson(
        fixture('monitoring/statistics_response.json')['data'] as Json,
      );
      expect(chart.hasLimits, isTrue);
      expect(chart.ucl, 14.3831);
      expect(chart.outOfControlReadings.single.deviation, 3.44);
      expect(chart.readings, hasLength(3));
    });

    test('con una sola lectura no hay límites ni Cp', () {
      final chart = ControlChart.fromJson(const {
        'total_readings': 1,
        'mean': 4,
        'cp': null,
      });
      expect(chart.hasLimits, isFalse);
      expect(chart.cp, isNull);
    });
  });

  group('SensorFilter', () {
    test('sin filtros devuelve todo', () {
      expect(const SensorFilter().apply(_sensors()), hasLength(3));
    });

    test('combina almacén, zona, tipo y calibración', () {
      const filter = SensorFilter(
        warehouseId: 1,
        zoneId: 11,
        type: SensorType.humidity,
        calibration: 'valid',
      );
      expect(filter.activeCount, 4);
      expect(filter.apply(_sensors()).single.name, 'Higrómetro bodega');
    });

    test('cambiar de almacén descarta la zona', () {
      final filter = const SensorFilter().withZone(10).withWarehouse(2);
      expect(filter.zoneId, isNull);
      expect(filter.apply(_sensors()), isEmpty);
    });
  });

  group('repositorio', () {
    late FakeHttpAdapter adapter;
    late ProviderContainer container;
    late MonitoringRepository repository;
    final saved = envelope({'id': 5, 'name': 'Nevera 2'});

    setUp(() async {
      adapter = FakeHttpAdapter();
      container = ProviderContainer(
        retry: noAutoRetry,
        overrides: await baseOverrides(
          adapter: adapter,
          store: InMemoryTokenStore(),
          clock: TestClock(DateTime(2026, 11, 24, 8)),
        ),
      );
      addTearDown(container.dispose);
      repository = container.read(monitoringRepositoryProvider);
    });

    test('crear sin certificado envía JSON', () async {
      adapter.on('POST', '/sensors', status: 201, body: saved);
      await repository.createSensor(_draft);
      expect(adapter.requests.single.data, _draft.toJson());
    });

    test('crear con certificado envía un solo multipart', () async {
      adapter.on('POST', '/sensors', status: 201, body: saved);
      await repository.createSensor(_draft, certificate: _certificate());

      final data = adapter.requests.single.data as FormData;
      expect(_fields(data), containsPair('zone_id', '10'));
      expect(
        _fields(data),
        containsPair('certificate_expires_at', '2027-11-24'),
      );
      expect(data.files.single.key, 'certificate_file');
      expect(data.files.single.value.filename, 'cert.pdf');
    });

    test('editar, desactivar y retirar certificado', () async {
      adapter
        ..on('PUT', '/sensors/5', body: saved)
        ..on('DELETE', '/sensors/5', body: envelope(null))
        ..on('DELETE', '/calibrations/3', body: envelope(null));
      await repository.updateSensor(5, _draft);
      await repository.deactivateSensor(5);
      await repository.deleteCalibration(3);
      expect(adapter.requests.map((r) => r.method), [
        'PUT',
        'DELETE',
        'DELETE',
      ]);
    });

    test('cargar certificado usa los campos sin prefijo', () async {
      adapter.on(
        'POST',
        '/sensors/1/calibrations',
        status: 201,
        body: envelope({'id': 8}),
      );
      await repository.uploadCalibration(1, _certificate());

      final data = adapter.requests.single.data as FormData;
      expect(_fields(data), containsPair('certificate_number', 'CAL-9'));
      expect(data.files.single.key, 'file');
    });

    test('422 llega con los errores por campo', () async {
      adapter.on(
        'POST',
        '/sensors',
        status: 422,
        body: errorBody(
          'Datos inválidos.',
          extra: {
            'errors': {
              'name': ['El nombre es obligatorio.'],
            },
          },
        ),
      );
      await expectLater(
        repository.createSensor(_draft),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.firstErrorFor('name'),
            'name',
            'El nombre es obligatorio.',
          ),
        ),
      );
    });

    test('estadísticas y zonas piden las rutas esperadas', () async {
      adapter
        ..on(
          'GET',
          '/sensors/1/statistics',
          body: fixture('monitoring/statistics_response.json'),
        )
        ..on('GET', '/zones', body: fixture('monitoring/zones_response.json'));
      await repository.controlChart(
        1,
        from: DateTime(2026, 10, 25),
        to: DateTime(2026, 11, 24),
      );
      final zones = await container.read(zoneRepositoryProvider).list();

      expect(adapter.requests.first.queryParameters, {
        'date_from': '2026-10-25',
        'date_to': '2026-11-24',
      });
      expect(zones, hasLength(3));
    });
  });
}
