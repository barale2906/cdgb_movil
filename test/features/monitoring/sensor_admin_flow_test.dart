import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_file_picker.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/text_scale.dart';

const _menu = 'auth/menu_monitoring_response.json';
const List<String> _read = ['sensores.ver', 'lecturas.ver'];
const List<String> _create = [
  ..._read,
  'sensores.crear',
  'zonas.ver',
  'almacenes.ver',
];
const List<String> _edit = [
  ..._read,
  'sensores.editar',
  'zonas.ver',
  'almacenes.ver',
];

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> openMonitoring(
    WidgetTester tester,
    List<String> permissions,
  ) async {
    tester.view
      ..physicalSize = const Size(800, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    harness
      ..stubSignedInUser(permissions: permissions, menu: _menu)
      ..storeSession();
    harness.adapter
      ..on('GET', '/sensors', body: fixture('monitoring/sensors_response.json'))
      ..on('GET', '/zones', body: fixture('monitoring/zones_response.json'))
      ..on(
        'GET',
        '/sensors/1/readings',
        body: fixture('monitoring/readings_response.json'),
      )
      ..on(
        'GET',
        '/sensors/1/trend',
        body: fixture('monitoring/trend_response.json'),
      )
      ..on(
        'GET',
        '/sensors/1/statistics',
        body: fixture('monitoring/statistics_response.json'),
      )
      ..on(
        'GET',
        '/sensors/1/calibrations',
        body: fixture('monitoring/calibrations_response.json'),
      );
    await harness.pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Más'),
      ),
    );
    await AppHarness.settle(tester);
    await tester.tap(find.text('Monitoreo').last);
    await AppHarness.settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await AppHarness.settle(tester, frames: 2);
    await tester.tap(finder);
    await AppHarness.settle(tester);
  }

  Future<void> openSensor(WidgetTester tester) =>
      tap(tester, find.text('Nevera farmacia'));

  Future<void> openMenu(WidgetTester tester, String option) async {
    await tap(tester, find.byWidgetPredicate((w) => w is PopupMenuButton));
    await tap(tester, find.text(option));
  }

  /// Elige el día de hoy en el calendario de la fecha [label].
  Future<void> pickToday(WidgetTester tester, String label) async {
    await tap(tester, find.widgetWithText(InputDecorator, label));
    await tap(
      tester,
      find.text('ACEPTAR').evaluate().isEmpty
          ? find.text('Aceptar')
          : find.text('ACEPTAR'),
    );
  }

  Future<void> attachDocument(WidgetTester tester) async {
    harness.picker.document = fakeFile('certificado.pdf');
    await tap(tester, find.text('Elegir archivo (PDF o imagen)'));
    await tap(tester, find.text('Elegir un archivo (PDF o imagen)'));
  }

  Future<void> fillNewSensor(WidgetTester tester) async {
    await tap(tester, find.text('Nuevo equipo'));
    await pickOption(tester, 'Zona', 'Zona fría');
    await enterField(tester, 'Nombre del equipo', 'Nevera 2');
  }

  group('equipos', () {
    testWidgets('sin permisos de escritura no hay acciones', (tester) async {
      await openMonitoring(tester, _read);
      expect(find.text('Nuevo equipo'), findsNothing);

      await openSensor(tester);
      expect(find.byWidgetPredicate((w) => w is PopupMenuButton), findsNothing);

      await tap(tester, find.text('Calibraciones'));
      expect(find.text('Cargar certificado'), findsNothing);
      expect(find.text('Retirar certificado'), findsNothing);
    });

    testWidgets('crea un equipo, avisa y recarga la lista', (tester) async {
      harness.adapter.on(
        'POST',
        '/sensors',
        status: 201,
        body: envelope({'id': 9, 'name': 'Nevera 2'}),
      );
      await openMonitoring(tester, _create);
      await fillNewSensor(tester);
      expect(find.textContaining('temperatura 2–8 °C'), findsOneWidget);

      await tap(tester, find.text('Crear equipo'));

      expect(harness.adapter.callsTo('POST', '/sensors').single.data, {
        'zone_id': 10,
        'name': 'Nevera 2',
        'type': 'temperature',
        'unit': '°C',
      });
      expect(find.text('Equipo creado.'), findsOneWidget);
      expect(harness.adapter.callsTo('GET', '/sensors'), hasLength(2));
    });

    testWidgets('exige zona y nombre; no ofrece zonas inactivas', (
      tester,
    ) async {
      await openMonitoring(tester, _create);
      await tap(tester, find.text('Nuevo equipo'));
      await tap(tester, find.text('Crear equipo'));

      expect(find.text('Este campo es obligatorio.'), findsWidgets);
      expect(find.text('Zona cerrada'), findsNothing);
      expect(harness.adapter.callsTo('POST', '/sensors'), isEmpty);
    });

    testWidgets('con certificado exige archivo y envía multipart', (
      tester,
    ) async {
      harness.adapter.on(
        'POST',
        '/sensors',
        status: 201,
        body: envelope({'id': 9, 'name': 'Nevera 2'}),
      );
      await openMonitoring(tester, _create);
      await fillNewSensor(tester);
      await tap(tester, find.text('Adjuntar certificado de calibración'));
      await tap(tester, find.text('Crear equipo'));
      expect(find.text('Adjunte el archivo del certificado.'), findsOneWidget);
      expect(harness.adapter.callsTo('POST', '/sensors'), isEmpty);

      await attachDocument(tester);
      await pickToday(tester, 'Fecha de vencimiento');
      await tap(tester, find.text('Crear equipo'));

      final data =
          harness.adapter.callsTo('POST', '/sensors').single.data as FormData;
      expect(data.files.single.key, 'certificate_file');
      expect(
        data.fields.map((f) => f.key),
        containsAll(['zone_id', 'name', 'certificate_expires_at']),
      );
    });

    testWidgets('un 422 se muestra en el campo y conserva lo escrito', (
      tester,
    ) async {
      harness.adapter.on(
        'POST',
        '/sensors',
        status: 422,
        body: errorBody(
          'Revise los datos.',
          extra: {
            'errors': {
              'name': ['El nombre ya está en uso.'],
            },
          },
        ),
      );
      await openMonitoring(tester, _create);
      await fillNewSensor(tester);
      await tap(tester, find.text('Crear equipo'));

      expect(find.text('El nombre ya está en uso.'), findsOneWidget);
      expect(find.text('Nevera 2'), findsOneWidget);
    });

    testWidgets('tras un timeout pide revisar y no reintenta', (tester) async {
      harness.adapter.onError(
        'POST',
        '/sensors',
        DioExceptionType.receiveTimeout,
      );
      await openMonitoring(tester, _create);
      await fillNewSensor(tester);
      await tap(tester, find.text('Crear equipo'));

      expect(find.textContaining('Revise la lista de equipos'), findsOneWidget);
      expect(harness.adapter.callsTo('POST', '/sensors'), hasLength(1));
    });

    testWidgets('editar conserva el código del equipo', (tester) async {
      harness.adapter.on(
        'PUT',
        '/sensors/1',
        body: envelope({'id': 1, 'name': 'Nevera principal'}),
      );
      await openMonitoring(tester, _edit);
      await openSensor(tester);
      await openMenu(tester, 'Editar equipo');
      await enterField(tester, 'Nombre del equipo', 'Nevera principal');
      await tap(tester, find.text('Guardar equipo'));

      expect(harness.adapter.callsTo('PUT', '/sensors/1').single.data, {
        'zone_id': 10,
        'name': 'Nevera principal',
        'type': 'temperature',
        'unit': '°C',
        'code': 'T-01',
        'is_active': true,
      });
      expect(find.text('Equipo actualizado.'), findsOneWidget);
    });

    testWidgets('desactiva tras confirmar', (tester) async {
      harness.adapter.on('DELETE', '/sensors/1', body: envelope(null));
      await openMonitoring(tester, [..._read, 'sensores.eliminar']);
      await openSensor(tester);
      await openMenu(tester, 'Desactivar equipo');
      expect(harness.adapter.callsTo('DELETE', '/sensors/1'), isEmpty);

      await tap(
        tester,
        find.widgetWithText(FilledButton, 'Desactivar equipo'),
      );

      expect(harness.adapter.callsTo('DELETE', '/sensors/1'), hasLength(1));
      expect(find.text('Equipo desactivado.'), findsOneWidget);
    });

    testWidgets('filtra por calibración', (tester) async {
      await openMonitoring(tester, _read);
      expect(find.textContaining('Calibración de equipos'), findsOneWidget);

      await tap(tester, find.text('Filtros'));
      await pickOption(tester, 'Calibración', 'Sin certificado');

      expect(find.text('Nevera farmacia'), findsNothing);
      expect(find.text('Sensor sin datos'), findsOneWidget);
      expect(find.text('Filtros (1 activos)'), findsOneWidget);
    });
  });

  group('certificados', () {
    Future<void> openCalibrations(WidgetTester tester) async {
      await openMonitoring(tester, [..._read, 'sensores.editar']);
      await openSensor(tester);
      await tap(tester, find.text('Calibraciones'));
    }

    testWidgets('carga un certificado y recarga el historial', (tester) async {
      harness.adapter.on(
        'POST',
        '/sensors/1/calibrations',
        status: 201,
        body: envelope({'id': 8}),
      );
      await openCalibrations(tester);
      await tap(tester, find.text('Cargar certificado'));
      await attachDocument(tester);
      await pickToday(tester, 'Fecha de vencimiento');
      await enterField(tester, 'Laboratorio (opcional)', 'Laboratorio Uno');
      await tap(
        tester,
        find.widgetWithText(FilledButton, 'Cargar certificado'),
      );

      final data =
          harness.adapter.callsTo('POST', '/sensors/1/calibrations').single.data
              as FormData;
      expect(data.files.single.value.filename, 'certificado.pdf');
      expect(
        Map.fromEntries(data.fields)['laboratory'],
        'Laboratorio Uno',
      );
      expect(find.text('Certificado cargado.'), findsOneWidget);
      expect(
        harness.adapter.callsTo('GET', '/sensors/1/calibrations'),
        hasLength(2),
      );
    });

    testWidgets('sin archivo ni vencimiento no envía', (tester) async {
      await openCalibrations(tester);
      await tap(tester, find.text('Cargar certificado'));
      await tap(
        tester,
        find.widgetWithText(FilledButton, 'Cargar certificado'),
      );

      expect(find.text('Adjunte el archivo del certificado.'), findsOneWidget);
      expect(
        harness.adapter.callsTo('POST', '/sensors/1/calibrations'),
        isEmpty,
      );
    });

    testWidgets('un archivo de más de 10 MB se rechaza', (tester) async {
      await openCalibrations(tester);
      await tap(tester, find.text('Cargar certificado'));
      harness.picker.document = fakeFile('grande.pdf', size: 11 * 1024 * 1024);
      await tap(tester, find.text('Elegir archivo (PDF o imagen)'));
      await tap(tester, find.text('Elegir un archivo (PDF o imagen)'));

      expect(find.textContaining('supera los 10 MB'), findsOneWidget);
      expect(find.text('grande.pdf'), findsNothing);
    });

    testWidgets('retira un certificado tras confirmar', (tester) async {
      harness.adapter.on('DELETE', '/calibrations/3', body: envelope(null));
      await openCalibrations(tester);
      await tap(tester, find.text('Retirar certificado').first);
      expect(
        find.textContaining('volverá a quedar como vigente'),
        findsOneWidget,
      );
      await tap(
        tester,
        find.widgetWithText(FilledButton, 'Retirar certificado'),
      );

      expect(
        harness.adapter.callsTo('DELETE', '/calibrations/3'),
        hasLength(1),
      );
      expect(find.text('Certificado retirado.'), findsOneWidget);
    });
  });

  testWidgets('control estadístico: capacidad, límites y puntos fuera', (
    tester,
  ) async {
    await openMonitoring(tester, _read);
    await openSensor(tester);
    await tap(tester, find.text('Control estadístico'));

    expect(find.text('PROCESO NO CAPAZ'), findsOneWidget);
    expect(find.text('Límite de control superior'), findsOneWidget);
    expect(find.text('14,38 °C'), findsOneWidget);
    expect(find.text('Lecturas fuera de control'), findsOneWidget);
    expect(find.textContaining('3,44 desviaciones'), findsOneWidget);
  });

  testWidgets('con texto al 200 % las pantallas nuevas no se desbordan', (
    tester,
  ) async {
    await openMonitoring(tester, [..._create, 'sensores.editar']);
    phoneWithDoubleText(tester);
    await AppHarness.settle(tester);
    await tap(tester, find.text('Filtros'));
    await tap(tester, find.text('Nuevo equipo'));
    await tap(tester, find.text('Adjuntar certificado de calibración'));
    expect(tester.takeException(), isNull);

    await tap(tester, find.byType(BackButton));
    await openSensor(tester);
    await tap(tester, find.text('Control estadístico'));
    expect(tester.takeException(), isNull);

    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Calibraciones'));
    expect(tester.takeException(), isNull);
  });
}
