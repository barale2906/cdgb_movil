import 'package:dio/dio.dart' show FormData;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/network/api_response.dart';
import 'package:sga_bojanini/features/assets/data/asset_enums.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/data/maintenance_repository.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_file_picker.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

const _view = ['activos.ver', 'activos_mantenimientos.ver'];
const List<String> _all = [
  ..._view,
  'activos_mantenimientos.programar',
  'activos_mantenimientos.ejecutar',
  'activos_mantenimientos.cancelar',
];
const _menu = 'auth/menu_assets_response.json';
const _menuTooltip = 'Acciones del mantenimiento';

Json _data(String name) => fixture('assets/$name')['data'] as Json;

void main() {
  group('contrato y consultas', () {
    test('el detalle trae soportes, firmas y quién registró', () {
      final item = AssetMaintenance.fromJson(
        _data('maintenance_33_response.json'),
      );
      expect(item.documents.single.maintenanceId, 33);
      expect(item.signatures.single.role, 'delivered_by');
      expect(item.registeredBy?.name, 'Usuario Prueba');
      expect(item.responsibleName, 'Usuario Prueba');
    });

    test('el responsable externo muestra proveedor y técnico', () {
      final item = AssetMaintenance.fromJson({
        ..._data('maintenance_33_response.json'),
        'technician': null,
        'supplier': {'id': 4, 'name': 'Proveedor Uno'},
        'external_technician_name': 'Técnico Externo',
      });
      expect(item.responsibleName, 'Proveedor Uno — Técnico Externo');
    });

    test('los filtros del cronograma viajan con el mes completo', () {
      final query = MaintenanceQuery(
        status: MaintenanceStatus.cancelled,
        type: MaintenanceType.calibration,
        assetType: AssetType.biomedical,
        siteId: 1,
        month: DateTime(2028, 2),
      );
      expect(query.toParams(), {
        'status': 'cancelled',
        'maintenance_type': 'calibration',
        'asset_type': 'biomedical',
        'site_id': 1,
        'from': '2028-02-01',
        'to': '2028-02-29',
      });
    });

    test('el historial de un activo recorre todas las páginas', () async {
      final adapter = FakeHttpAdapter()
        ..on(
          'GET',
          '/assets/maintenances',
          body: pagedBody([
            _data('maintenance_33_response.json'),
          ], lastPage: 2),
        )
        ..on(
          'GET',
          '/assets/maintenances',
          body: pagedBody(
            [_data('maintenance_32_response.json')],
            page: 2,
            lastPage: 2,
          ),
        );
      final container = ProviderContainer(
        overrides: await baseOverrides(
          adapter: adapter,
          store: InMemoryTokenStore(),
          clock: TestClock(DateTime(2026, 11, 24)),
        ),
      );
      addTearDown(container.dispose);
      final items = await container
          .read(maintenanceRepositoryProvider)
          .forAsset(7);

      expect(
        [for (final item in items) item.id],
        [
          32,
          33,
        ],
        reason: 'lo reciente primero',
      );
      expect(adapter.requests.map((r) => r.queryParameters), [
        {'asset_id': 7, 'page': 1, 'per_page': 100},
        {'asset_id': 7, 'page': 2, 'per_page': 100},
      ]);
    });
  });

  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> start(
    WidgetTester tester, {
    List<String> permissions = _all,
    Map<String, Object?> asset = const {},
  }) async {
    tester.view
      ..physicalSize = const Size(800, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (asset.isNotEmpty) {
      final body = fixture('assets/asset_response.json');
      (body['data'] as Json).addAll(asset);
      harness.adapter.on('GET', '/assets/7', body: body);
    }
    harness
      ..stubSignedInUser(permissions: permissions, menu: _menu)
      ..stubAssetsReads()
      ..storeSession();
    await harness.pump(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await AppHarness.settle(tester);
  }

  Future<void> openAsset(WidgetTester tester) async {
    await tap(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Activos'),
      ),
    );
    await tap(tester, find.text('Monitor de signos vitales').first);
  }

  Future<void> openTab(WidgetTester tester) async {
    await openAsset(tester);
    await tap(tester, find.widgetWithText(Tab, 'Mantenimiento'));
  }

  Future<void> openSchedule(WidgetTester tester) async {
    await tap(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Más'),
      ),
    );
    await tap(tester, find.text('Mantenimientos').last);
  }

  Map<String, dynamic> lastQuery() => harness.adapter
      .callsTo('GET', '/assets/maintenances')
      .last
      .queryParameters;

  group('pestaña Mantenimiento de la ficha', () {
    testWidgets('lista las órdenes del activo con sus acciones', (
      tester,
    ) async {
      await start(tester);
      await openTab(tester);

      expect(find.text('Órdenes e historial'), findsOneWidget);
      expect(lastQuery()['asset_id'], 7);
      expect(find.byTooltip(_menuTooltip), findsWidgets);
      expect(find.text('VENCIDO'), findsWidgets);
    });

    testWidgets('desde el menú se inicia y se refrescan planes y órdenes', (
      tester,
    ) async {
      await start(tester);
      harness.adapter.on(
        'POST',
        '/assets/maintenances/31/start',
        body: fixture('assets/maintenance_31_response.json'),
      );
      await openTab(tester);
      final plansBefore = harness.adapter
          .callsTo('GET', '/assets/7/maintenance-plans')
          .length;
      final ordersBefore = harness.adapter
          .callsTo('GET', '/assets/maintenances')
          .length;

      // La orden 31 (programada) es la última: la lista va de nueva a vieja.
      await tap(tester, find.byTooltip(_menuTooltip).last);
      expect(find.text('Registrar ejecución'), findsOneWidget);
      expect(find.text('Reprogramar'), findsOneWidget);
      expect(find.text('Cancelar mantenimiento'), findsOneWidget);
      await tap(tester, find.text('Iniciar mantenimiento'));
      await tap(tester, find.text('Iniciar mantenimiento').last);

      expect(find.text('Mantenimiento iniciado.'), findsOneWidget);
      expect(
        harness.adapter.callsTo('GET', '/assets/7/maintenance-plans').length,
        greaterThan(plansBefore),
      );
      expect(
        harness.adapter.callsTo('GET', '/assets/maintenances').length,
        greaterThan(ordersBefore),
      );
    });

    testWidgets('un activo dado de baja solo se consulta', (tester) async {
      await start(tester, asset: {'status': 'retired'});
      await openTab(tester);

      expect(find.text('Programar mantenimiento'), findsNothing);
      expect(find.text('Agregar plan'), findsNothing);
      expect(find.byTooltip('Eliminar plan'), findsNothing);
      await tap(tester, find.byTooltip(_menuTooltip).last);
      expect(find.text('Iniciar mantenimiento'), findsNothing);
      expect(find.text('Reporte del mantenimiento (PDF)'), findsOneWidget);
    });

    testWidgets('un activo sin mantenimiento no tiene la pestaña', (
      tester,
    ) async {
      await start(tester, asset: {'requires_maintenance': false});
      await openAsset(tester);

      expect(find.widgetWithText(Tab, 'Mantenimiento'), findsNothing);
      expect(find.text('Próximo mantenimiento'), findsNothing);
    });

    testWidgets('los datos muestran el próximo mantenimiento', (tester) async {
      await start(tester);
      await openAsset(tester);

      expect(find.text('Próximo mantenimiento'), findsOneWidget);
      expect(find.text('Preventivo — 10/11/2026'), findsOneWidget);
    });
  });

  group('eliminar un plan', () {
    Future<void> confirmDelete(WidgetTester tester) async {
      await openTab(tester);
      await tap(tester, find.byTooltip('Eliminar plan').first);
      expect(
        find.textContaining('Se cancela su orden programada'),
        findsOneWidget,
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Eliminar plan'));
    }

    testWidgets('pide confirmación y lo elimina', (tester) async {
      await start(tester);
      harness.adapter.on(
        'DELETE',
        '/assets/maintenance-plans/2',
        body: envelope(null),
      );
      await confirmDelete(tester);

      expect(
        harness.adapter.callsTo('DELETE', '/assets/maintenance-plans/2'),
        hasLength(1),
      );
      expect(find.text('Plan eliminado.'), findsOneWidget);
    });

    testWidgets('con mantenimientos realizados muestra el motivo', (
      tester,
    ) async {
      await start(tester);
      harness.adapter.on(
        'DELETE',
        '/assets/maintenance-plans/2',
        status: 409,
        body: errorBody('No se puede eliminar el plan. Desactívelo.'),
      );
      await confirmDelete(tester);

      expect(
        find.text('No se puede eliminar el plan. Desactívelo.'),
        findsOneWidget,
      );
    });
  });

  group('soportes de un mantenimiento', () {
    const upload = [..._view, 'activos_documentos.cargar'];

    Future<void> openCompleted(WidgetTester tester) async {
      harness.adapter.on(
        'GET',
        '/assets/maintenances',
        body: pagedBody([_data('maintenance_33_response.json')]),
      );
      await openSchedule(tester);
      // La respuesta registrada aquí llega en la segunda consulta.
      await tap(tester, find.widgetWithText(ChoiceChip, 'Realizado'));
      await tap(tester, find.text('Monitor de signos vitales').first);
    }

    testWidgets('muestra soportes, firmas y quién registró', (tester) async {
      await start(tester, permissions: _view);
      await openCompleted(tester);

      expect(find.text('Reporte firmado'), findsOneWidget);
      expect(find.textContaining('100200300'), findsOneWidget);
      expect(find.text('Registrado por'), findsOneWidget);
      expect(find.text('Agregar soporte'), findsNothing, reason: 'sin permiso');
    });

    testWidgets('adjuntar lo sube ligado al mantenimiento', (tester) async {
      await start(tester, permissions: upload);
      harness.picker.camera = fakeFile('foto.png', image: true);
      harness.adapter.on(
        'POST',
        '/assets/7/documents',
        status: 201,
        body: fixture('assets/document_saved_response.json'),
      );
      await openCompleted(tester);

      await tap(tester, find.text('Agregar soporte'));
      await tap(tester, find.text('Tomar una foto'));
      await tap(tester, find.widgetWithText(FilledButton, 'Subir documento'));

      final form =
          harness.adapter.callsTo('POST', '/assets/7/documents').single.data
              as FormData;
      final fields = {for (final f in form.fields) f.key: f.value};
      expect(fields['maintenance_id'], '33');
      expect(fields['document_type'], 'photo', reason: 'sugerido');
    });
  });

  group('filtros del cronograma', () {
    testWidgets('cancelados', (tester) async {
      await start(tester);
      await openSchedule(tester);
      await tap(tester, find.widgetWithText(ChoiceChip, 'Cancelado'));

      expect(lastQuery()['status'], 'cancelled');
    });

    testWidgets('por mes y de vuelta a todas las fechas', (tester) async {
      await start(tester);
      await openSchedule(tester);

      await tap(tester, find.byTooltip('Mes siguiente'));
      expect(lastQuery()['from'], '2026-11-01');
      expect(lastQuery()['to'], '2026-11-30');
      await tap(tester, find.byTooltip('Mes siguiente'));
      expect(lastQuery()['from'], '2026-12-01');
      await tap(tester, find.byTooltip('Todas las fechas'));
      expect(find.text('Todas las fechas'), findsOneWidget);
    });

    testWidgets('por tipo de mantenimiento', (tester) async {
      await start(tester);
      await openSchedule(tester);
      await tap(tester, find.byTooltip('Filtros'));
      await tap(
        tester,
        find.byWidgetPredicate(
          (w) =>
              w is DropdownButtonFormField &&
              w.decoration.labelText == 'Tipo de mantenimiento',
        ),
      );
      await tap(tester, find.text('Calibración').last);
      await tap(tester, find.text('Aplicar filtros'));

      expect(lastQuery()['maintenance_type'], 'calibration');
    });
  });

  group('registrar la ejecución', () {
    Future<void> openForm(WidgetTester tester) async {
      await openSchedule(tester);
      await tap(tester, find.text('Monitor de signos vitales').first);
      await tap(tester, find.text('Registrar ejecución'));
    }

    testWidgets('parte del responsable asignado y envía la hora', (
      tester,
    ) async {
      final order = fixture('assets/maintenance_31_response.json');
      (order['data'] as Json).addAll({
        'performed_by_type': 'external',
        'supplier': {'id': 4, 'name': 'Droguería Proveedor S.A.S.'},
      });
      harness.adapter.on('GET', '/assets/maintenances/31', body: order);
      await start(tester);
      await openForm(tester);

      expect(find.text('Nombre del técnico externo'), findsOneWidget);
      expect(find.text('Droguería Proveedor S.A.S.'), findsOneWidget);
      expect(find.text('Hora de ejecución'), findsOneWidget);
    });

    testWidgets('con técnico externo la entrega se firma en pantalla', (
      tester,
    ) async {
      await start(tester);
      harness.adapter.on(
        'GET',
        '/auth/me/signature',
        body: fixture('inventory/signature_response.json'),
      );
      await openForm(tester);
      await tap(tester, find.text('Proveedor externo'));
      await tap(tester, find.text('Registrar firmas (opcional)'));

      // Nombre y documento de quien entrega, aunque el usuario tenga firma.
      expect(find.text('Nombre completo'), findsOneWidget);
    });
  });
}
