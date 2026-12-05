import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _read = ['activos.ver', 'activos_mantenimientos.ver'];
const List<String> _all = [
  ..._read,
  'activos.exportar',
  'activos_catalogos.crear',
  'activos_catalogos.editar',
  'activos_catalogos.eliminar',
  'sedes.crear',
  'sedes.editar',
  'sedes.eliminar',
];

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> openAssets(
    WidgetTester tester, {
    List<String> permissions = _all,
    bool tallScreen = true,
  }) async {
    if (tallScreen) useTallScreen(tester);
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_assets_response.json',
      )
      ..stubAssetsReads()
      ..storeSession();
    harness.adapter
      ..on(
        'GET',
        '/assets/categories',
        body: fixture('assets/categories_response.json'),
      )
      ..on('GET', '/sites', body: fixture('sites/sites_response.json'))
      ..on(
        'GET',
        '/assets/maintenances',
        body: fixture('assets/maintenances_response.json'),
      )
      ..onBytes('GET', '/assets/labels', [1, 2, 3])
      ..onBytes('GET', '/assets/reports/inventory', [1, 2])
      ..onBytes('GET', '/assets/reports/maintenance-schedule', [1]);
    await harness.pump(tester);
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Activos'),
      ),
    );
  }

  Future<void> openTab(WidgetTester tester, String tab) =>
      tapAndSettle(tester, find.widgetWithText(Tab, tab));

  Future<void> choose(WidgetTester tester, String record, String option) async {
    await tapAndSettle(tester, find.byTooltip('Opciones de $record'));
    await tapAndSettle(tester, find.text(option).last);
  }

  Map<String, dynamic> sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data as Map<String, dynamic>;

  testWidgets('solo con lectura no ofrece ninguna escritura', (tester) async {
    await openAssets(tester, permissions: _read);
    await openTab(tester, 'Categorías');
    expect(find.text('Equipos biomédicos'), findsOneWidget);
    expect(find.text('Nueva categoría'), findsNothing);
    expect(find.byTooltip('Opciones de Equipos biomédicos'), findsNothing);

    await openTab(tester, 'Sedes');
    expect(find.text('Sede Principal'), findsOneWidget);
    expect(find.text('Nueva sede'), findsNothing);
    expect(find.byTooltip('Opciones de Sede Principal'), findsNothing);
  });

  group('categorías', () {
    testWidgets('crea una categoría', (tester) async {
      harness.adapter.on(
        'POST',
        '/assets/categories',
        status: 201,
        body: envelope(null),
      );
      await openAssets(tester);
      await openTab(tester, 'Categorías');
      await tapAndSettle(tester, find.text('Nueva categoría'));
      await tapAndSettle(tester, find.text('Crear categoría'));
      expect(find.text('Este campo es obligatorio.'), findsNWidgets(3));

      await enterField(tester, 'Nombre', 'Laboratorio');
      await enterField(tester, 'Código', 'LAB');
      await pickOption(tester, 'Tipo', 'Biomédico');
      await tapAndSettle(tester, find.text('Crear categoría'));

      expect(sent('POST', '/assets/categories'), {
        'code': 'LAB',
        'name': 'Laboratorio',
        'asset_type': 'biomedical',
        'description': null,
        'is_active': true,
      });
      expect(find.text('Categoría creada.'), findsOneWidget);
    });

    testWidgets('al editar conserva los datos', (tester) async {
      harness.adapter.on('PUT', '/assets/categories/2', body: envelope(null));
      await openAssets(tester);
      await openTab(tester, 'Categorías');
      await choose(tester, 'Equipos biomédicos', 'Editar');
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/assets/categories/2'), {
        'code': 'BIO',
        'name': 'Equipos biomédicos',
        'asset_type': 'biomedical',
        'description': 'Equipos de prueba',
        'is_active': true,
      });
    });

    testWidgets('si tiene activos, explica por qué no se elimina', (
      tester,
    ) async {
      harness.adapter.on(
        'DELETE',
        '/assets/categories/2',
        status: 409,
        body: errorBody('No se puede eliminar la categoría: tiene activos.'),
      );
      await openAssets(tester);
      await openTab(tester, 'Categorías');
      await choose(tester, 'Equipos biomédicos', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar categoría').last);

      expect(find.textContaining('tiene activos'), findsOneWidget);
    });
  });

  group('sedes y sitios', () {
    testWidgets('crea una sede', (tester) async {
      harness.adapter.on(
        'POST',
        '/sites',
        status: 201,
        body: envelope(null),
      );
      await openAssets(tester);
      await openTab(tester, 'Sedes');
      await tapAndSettle(tester, find.text('Nueva sede'));
      await enterField(tester, 'Nombre', 'Edificio 2');
      await tapAndSettle(tester, find.text('Crear sede'));

      expect(sent('POST', '/sites'), {
        'name': 'Edificio 2',
        'address': null,
        'is_active': true,
      });
    });

    testWidgets('agrega y edita un sitio de la sede', (tester) async {
      harness.adapter
        ..on('POST', '/assets/places', status: 201, body: envelope(null))
        ..on('PUT', '/assets/places/4', body: envelope(null));
      await openAssets(tester);
      await openTab(tester, 'Sedes');
      await choose(tester, 'Sede Principal', 'Agregar sitio');
      await enterField(tester, 'Nombre', 'Sala 2');
      await tapAndSettle(tester, find.text('Crear sitio'));

      expect(sent('POST', '/assets/places'), {
        'site_id': 1,
        'name': 'Sala 2',
        'is_active': true,
      });

      await tapAndSettle(tester, find.text('Sede Principal'));
      await choose(tester, 'Bodega', 'Editar');
      await tapAndSettle(tester, find.text('Sitio activo'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/assets/places/4'), {
        'site_id': 1,
        'name': 'Bodega',
        'is_active': false,
      });
    });

    testWidgets('elimina una sede sin sitios', (tester) async {
      harness.adapter.on('DELETE', '/sites/2', body: envelope(null));
      await openAssets(tester);
      await openTab(tester, 'Sedes');
      await choose(tester, 'Anexo', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar sede').last);

      expect(find.text('Sede eliminada.'), findsOneWidget);
    });
  });

  group('etiquetas y exportaciones', () {
    testWidgets('abre las etiquetas de la lista filtrada', (tester) async {
      await openAssets(tester);
      await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Operativo'));
      await tapAndSettle(tester, find.byTooltip('Imprimir y exportar'));
      await tapAndSettle(tester, find.text('Etiquetas de esta lista (PDF)'));

      expect(find.text('PDF 3 bytes'), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Etiquetas QR'), findsOneWidget);
      expect(
        harness.adapter.callsTo('GET', '/assets/labels').single.queryParameters,
        {'status': 'operational'},
      );
    });

    testWidgets('comparte el inventario en Excel', (tester) async {
      await openAssets(tester);
      await tapAndSettle(tester, find.byTooltip('Imprimir y exportar'));
      await tapAndSettle(tester, find.text('Exportar inventario (Excel)'));

      expect(harness.sharedFiles, [('inventario-activos.xlsx', 2)]);
    });

    testWidgets('sin permiso de exportar solo ofrece etiquetas', (
      tester,
    ) async {
      await openAssets(tester, permissions: _read);
      await tapAndSettle(tester, find.byTooltip('Imprimir y exportar'));

      expect(find.text('Exportar inventario (Excel)'), findsNothing);
      expect(find.text('Etiquetas de esta lista (PDF)'), findsOneWidget);
    });

    testWidgets('la ficha abre la etiqueta del activo', (tester) async {
      await openAssets(tester);
      await tapAndSettle(tester, find.text('Monitor de signos vitales'));
      await tapAndSettle(tester, find.text('Etiqueta QR (PDF)'));

      expect(find.widgetWithText(AppBar, 'Etiqueta QR'), findsOneWidget);
      expect(
        harness.adapter.callsTo('GET', '/assets/labels').single.queryParameters,
        {'ids': '7'},
      );
    });

    testWidgets('comparte el cronograma de mantenimiento', (tester) async {
      await openAssets(tester);
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Más'),
        ),
      );
      await tapAndSettle(tester, find.text('Mantenimientos').last);
      await tapAndSettle(
        tester,
        find.byTooltip('Exportar cronograma (Excel)'),
      );

      expect(harness.sharedFiles, [('cronograma-mantenimiento.xlsx', 1)]);
    });
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openAssets(tester, tallScreen: false);
    final tabs = find.byType(TabBar);
    for (final tab in ['Categorías', 'Sedes']) {
      await tester.dragUntilVisible(
        find.widgetWithText(Tab, tab),
        tabs,
        const Offset(-100, 0),
      );
      await openTab(tester, tab);
    }

    expect(tester.takeException(), isNull);
  });
}
