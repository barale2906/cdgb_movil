import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _read = ['generic-products.ver'];
const List<String> _all = [
  ..._read,
  'generic-products.crear',
  'generic-products.editar',
  'generic-products.eliminar',
];

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Solo si hace falta: `ensureVisible` sobre algo ya visible dentro de una
    // pestaña desplazaría también las pestañas.
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await AppHarness.settle(tester, frames: 2);
    }
    await tester.tap(finder);
    await AppHarness.settle(tester);
  }

  Future<void> openSettings(
    WidgetTester tester, {
    List<String> permissions = _all,
    bool tallScreen = true,
  }) async {
    if (tallScreen) {
      tester.view
        ..physicalSize = const Size(800, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_catalog_response.json',
      )
      ..storeSession();
    final categories = fixture('catalog/categories_response.json');
    final units = fixture('catalog/units_response.json');
    final classifications = fixture('catalog/classifications_response.json');
    harness.adapter
      ..on(
        'GET',
        '/generic-products',
        body: fixture('catalog/products_list_response.json'),
      )
      ..on('GET', '/categories', body: categories)
      ..on(
        'GET',
        '/categories/2',
        body: envelope((categories['data'] as List)[1]),
      )
      ..on('GET', '/units-of-measure', body: units)
      ..on(
        'GET',
        '/units-of-measure/8',
        body: envelope((units['data'] as List)[1]),
      )
      ..on('GET', '/product-classifications', body: classifications)
      ..on(
        'GET',
        '/product-classifications/3',
        body: envelope((classifications['data'] as List).first),
      );
    await harness.pump(tester);
    await tester.tap(find.text('Catálogo').last);
    await AppHarness.settle(tester);
    await tap(
      tester,
      find.byTooltip('Categorías, unidades y clasificaciones'),
    );
  }

  Future<void> openTab(WidgetTester tester, String tab) =>
      tap(tester, find.widgetWithText(Tab, tab));

  Future<void> choose(WidgetTester tester, String record, String option) async {
    await tap(tester, find.byTooltip('Opciones de $record'));
    await tap(tester, find.text(option).last);
  }

  Map<String, dynamic> sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data as Map<String, dynamic>;

  testWidgets('solo con lectura se consulta sin acciones', (tester) async {
    await openSettings(tester, permissions: _read);

    expect(find.text('Insumos'), findsOneWidget);
    expect(find.text('INACTIVO'), findsOneWidget);
    expect(find.text('Nueva categoría'), findsNothing);
    expect(find.byType(PopupMenuButton), findsNothing);
    expect(find.byTooltip('Opciones de Insumos'), findsNothing);
  });

  group('categorías', () {
    testWidgets('crea una generando el código y recarga la lista', (
      tester,
    ) async {
      harness.adapter.on(
        'POST',
        '/categories',
        status: 201,
        body: envelope(null),
      );
      await openSettings(tester);
      await tap(tester, find.text('Nueva categoría'));
      await tap(tester, find.text('Crear categoría'));
      expect(find.text('Este campo es obligatorio.'), findsOneWidget);

      await enterField(tester, 'Nombre', 'Equipos médicos');
      await pickOption(tester, 'Categoría superior', 'Insumos');
      await tap(tester, find.text('Crear categoría'));

      expect(sent('POST', '/categories'), {
        'name': 'Equipos médicos',
        'code': 'EQUIPOS-MEDICOS',
        'parent_id': 1,
        'description': null,
      });
      expect(find.text('Categoría creada.'), findsOneWidget);
      expect(
        harness.adapter.callsTo('GET', '/categories').length,
        greaterThan(1),
      );
    });

    testWidgets('al editar conserva sus datos y permite activarla', (
      tester,
    ) async {
      harness.adapter.on('PUT', '/categories/2', body: envelope(null));
      await openSettings(tester);
      await choose(tester, 'Jeringas', 'Editar');

      await tap(tester, find.text('Categoría activa'));
      await tap(tester, find.text('Guardar'));

      expect(sent('PUT', '/categories/2'), {
        'name': 'Jeringas',
        'code': 'JER',
        'parent_id': 1,
        'description': null,
        'is_active': true,
      });
      expect(find.text('Categoría actualizada.'), findsOneWidget);
    });

    testWidgets('si está en uso, explica por qué no se elimina', (
      tester,
    ) async {
      harness.adapter.on(
        'DELETE',
        '/categories/1',
        status: 409,
        body: errorBody(
          'No se puede eliminar la categoría porque está en uso '
          'por 2 productos.',
        ),
      );
      await openSettings(tester);
      await choose(tester, 'Insumos', 'Eliminar');
      await tap(tester, find.text('Eliminar categoría').last);

      expect(find.textContaining('en uso por 2 productos'), findsOneWidget);
      expect(find.text('Insumos'), findsOneWidget);
    });

    testWidgets('un código repetido se marca en su campo', (tester) async {
      harness.adapter.on(
        'POST',
        '/categories',
        status: 422,
        body: errorBody(
          'Error de validación.',
          extra: {
            'errors': {
              'code': ['Ya existe una categoría con este código.'],
            },
          },
        ),
      );
      await openSettings(tester);
      await tap(tester, find.text('Nueva categoría'));
      await enterField(tester, 'Nombre', 'Insumos');
      await tap(tester, find.text('Crear categoría'));

      expect(
        find.text('Ya existe una categoría con este código.'),
        findsOneWidget,
      );
    });
  });

  group('unidades', () {
    testWidgets('crea una unidad', (tester) async {
      harness.adapter.on(
        'POST',
        '/units-of-measure',
        status: 201,
        body: envelope(null),
      );
      await openSettings(tester);
      await openTab(tester, 'Unidades');
      await tap(tester, find.text('Nueva unidad'));

      await enterField(tester, 'Nombre', 'Frasco');
      await enterField(tester, 'Abreviatura', 'FCO');
      await tap(tester, find.text('Crear unidad'));

      expect(sent('POST', '/units-of-measure'), {
        'name': 'Frasco',
        'abbreviation': 'FCO',
        'is_base': false,
      });
      expect(find.text('Unidad creada.'), findsOneWidget);
    });

    testWidgets('edita y reactiva una unidad', (tester) async {
      harness.adapter.on('PUT', '/units-of-measure/8', body: envelope(null));
      await openSettings(tester);
      await openTab(tester, 'Unidades');
      await choose(tester, 'Caja', 'Editar');

      await tap(tester, find.text('Unidad activa'));
      await tap(tester, find.text('Guardar'));

      expect(
        sent('PUT', '/units-of-measure/8'),
        containsPair('is_active', true),
      );
    });

    testWidgets('un timeout al eliminar pide revisar antes de repetir', (
      tester,
    ) async {
      harness.adapter.onError(
        'DELETE',
        '/units-of-measure/8',
        DioExceptionType.receiveTimeout,
      );
      await openSettings(tester);
      await openTab(tester, 'Unidades');
      await choose(tester, 'Caja', 'Eliminar');
      await tap(tester, find.text('Eliminar unidad').last);

      expect(find.textContaining('pudo haberse guardado'), findsOneWidget);
      expect(
        harness.adapter.callsTo('DELETE', '/units-of-measure/8'),
        hasLength(1),
      );
    });
  });

  group('clasificaciones', () {
    testWidgets('edita los datos que pide', (tester) async {
      harness.adapter.on(
        'PUT',
        '/product-classifications/3',
        body: envelope(null),
      );
      await openSettings(tester);
      await openTab(tester, 'Clasificaciones');
      await choose(tester, 'Medicamento', 'Editar');
      expect(find.byType(SwitchListTile), findsNWidgets(6));

      await tap(tester, find.text('Nivel de riesgo'));
      await tap(tester, find.text('Concentración'));
      await tap(tester, find.text('Guardar'));

      expect(
        sent('PUT', '/product-classifications/3'),
        allOf(
          containsPair('has_risk_level', true),
          containsPair('has_concentration', false),
          containsPair('has_lab_brand', true),
        ),
      );
    });

    testWidgets('elimina tras confirmar y avisa del riesgo', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/product-classifications/3',
        body: envelope(null),
      );
      await openSettings(tester);
      await openTab(tester, 'Clasificaciones');
      await choose(tester, 'Medicamento', 'Eliminar');
      expect(find.textContaining('ningún producto la use'), findsOneWidget);

      await tap(tester, find.text('Eliminar clasificación').last);

      expect(find.text('Clasificación eliminada.'), findsOneWidget);
    });
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openSettings(tester, tallScreen: false);
    await openTab(tester, 'Unidades');
    await choose(tester, 'Caja', 'Editar');

    expect(tester.takeException(), isNull);
  });
}
