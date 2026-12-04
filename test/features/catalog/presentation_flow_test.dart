import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/catalog_stubs.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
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

  Future<void> openCatalog(
    WidgetTester tester, {
    List<String> permissions = _all,
    Map<String, dynamic>? detail,
    bool tallScreen = true,
  }) async {
    if (tallScreen) useTallScreen(tester);
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_catalog_response.json',
      )
      ..storeSession();
    stubCatalogLists(harness.adapter);
    harness.adapter.on(
      'GET',
      '/generic-products/5',
      body: detail ?? simpleProductBody(),
    );
    await harness.pump(tester);
    await tester.tap(find.text('Catálogo').last);
    await AppHarness.settle(tester);
  }

  Future<void> openPresentations(WidgetTester tester) async {
    await openCatalog(tester);
    await tapAndSettle(
      tester,
      find.byTooltip('Categorías, unidades y clasificaciones'),
    );
    await tapAndSettle(tester, find.widgetWithText(Tab, 'Presentaciones'));
  }

  Future<void> choose(WidgetTester tester, String record, String option) async {
    await tapAndSettle(tester, find.byTooltip('Opciones de $record'));
    await tapAndSettle(tester, find.text(option).last);
  }

  Map<String, dynamic> sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data as Map<String, dynamic>;

  group('catálogo de presentaciones', () {
    testWidgets('crea una de primer nivel', (tester) async {
      harness.adapter.on(
        'POST',
        '/presentations',
        status: 201,
        body: envelope(null),
      );
      await openPresentations(tester);
      await tapAndSettle(tester, find.text('Nueva presentación'));
      await enterField(tester, 'Nombre', 'Paca');
      await pickOption(tester, 'Tipo de contenedor', 'Unidad');
      await enterField(tester, 'Unidades base que contiene', '500');
      await tapAndSettle(tester, find.text('Crear presentación'));

      expect(sent('POST', '/presentations'), {
        'name': 'Paca',
        'code': 'PACA',
        'units_of_measure_id': 7,
        'parent_id': null,
        'quantity_per_parent': null,
        'factor_to_base': 500,
        'level': 1,
        'sort_order': 0,
      });
      expect(find.text('Presentación creada.'), findsOneWidget);
    });

    testWidgets('dentro de otra calcula nivel y contenido', (tester) async {
      harness.adapter.on(
        'POST',
        '/presentations',
        status: 201,
        body: envelope(null),
      );
      await openPresentations(tester);
      await tapAndSettle(tester, find.text('Nueva presentación'));
      await enterField(tester, 'Nombre', 'Sobre');
      await pickOption(tester, 'Tipo de contenedor', 'Unidad');
      await pickOption(tester, 'Presentación superior', 'Caja x 100');
      await enterField(tester, 'Cuántas caben en «Caja x 100»', '3');
      await tapAndSettle(tester, find.text('Crear presentación'));
      expect(find.textContaining('Debe dividir exactamente'), findsOneWidget);

      await enterField(tester, 'Cuántas caben en «Caja x 100»', '20');
      await AppHarness.settle(tester);
      expect(find.text('Contiene 5 unidades base.'), findsOneWidget);
      await tapAndSettle(tester, find.text('Crear presentación'));

      expect(
        sent('POST', '/presentations'),
        allOf(
          containsPair('parent_id', 20),
          containsPair('quantity_per_parent', 20),
          containsPair('factor_to_base', 5),
          containsPair('level', 2),
        ),
      );
    });

    testWidgets('con dependientes no deja cambiar su forma', (tester) async {
      harness.adapter.on('PUT', '/presentations/20', body: envelope(null));
      await openPresentations(tester);
      await choose(tester, 'Caja x 100', 'Editar');

      expect(find.textContaining('dependen de esta'), findsOneWidget);
      expect(find.text('Presentación superior'), findsNothing);
      await tapAndSettle(tester, find.text('Guardar'));

      expect(
        sent('PUT', '/presentations/20'),
        allOf(
          containsPair('factor_to_base', 100),
          containsPair('level', 1),
          containsPair('is_active', true),
        ),
      );
    });

    testWidgets('si está en uso, explica por qué no se elimina', (
      tester,
    ) async {
      harness.adapter.on(
        'DELETE',
        '/presentations/22',
        status: 409,
        body: errorBody('No se puede eliminar la presentación: está en uso.'),
      );
      await openPresentations(tester);
      await choose(tester, 'Bolsa antigua', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar presentación').last);

      expect(find.textContaining('está en uso'), findsOneWidget);
    });
  });

  group('presentaciones del producto', () {
    Future<void> openDetail(
      WidgetTester tester, {
      List<String> permissions = _all,
    }) async {
      await openCatalog(tester, permissions: permissions);
      await tapAndSettle(tester, find.text('Gasa estéril 10x10'));
    }

    testWidgets('solo con lectura se ven sin acciones', (tester) async {
      await openDetail(tester, permissions: _read);

      expect(find.text('Blíster x 10'), findsOneWidget);
      expect(find.text('PARA COMPRAS'), findsOneWidget);
      expect(find.text('Asignar presentación'), findsNothing);
      expect(find.byTooltip('Opciones de Caja x 100'), findsNothing);
    });

    testWidgets('cambia la presentación de compra', (tester) async {
      harness.adapter.on(
        'POST',
        '/generic-products/5/presentations/21',
        body: envelope(null),
      );
      await openDetail(tester);
      await choose(tester, 'Blíster x 10', 'Usar para compras');

      expect(sent('POST', '/generic-products/5/presentations/21'), {
        'is_purchase_default': true,
        'sort_order': 0,
      });
      expect(find.text('Presentación de compra actualizada.'), findsOneWidget);
    });

    testWidgets('quita una presentación tras confirmar', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/generic-products/5/presentations/21',
        body: envelope(null),
      );
      await openDetail(tester);
      await choose(tester, 'Blíster x 10', 'Quitar del producto');
      await tapAndSettle(tester, find.text('Quitar del producto').last);

      expect(find.text('Presentación quitada.'), findsOneWidget);
    });

    testWidgets('solo deja asignar las activas que no tiene', (tester) async {
      await openDetail(tester);
      await tapAndSettle(tester, find.text('Asignar presentación'));

      expect(find.textContaining('Ya asignada'), findsNWidgets(2));
      await tapAndSettle(tester, find.text('Bolsa antigua'));
      expect(find.text('Elegir presentación'), findsOneWidget);
    });
  });

  testWidgets('edita la receta de un kit conservando las notas', (
    tester,
  ) async {
    harness.adapter
      ..on(
        'GET',
        '/generic-products/5/kit-components',
        body: fixture('catalog/kit_components_response.json'),
      )
      ..on('PUT', '/generic-products/5/kit-components', body: envelope(null));
    await openCatalog(
      tester,
      detail: fixture('catalog/product_detail_response.json'),
    );
    await tapAndSettle(tester, find.text('Gasa estéril 10x10'));
    await tapAndSettle(tester, find.text('Editar receta'));
    await enterField(tester, 'Cantidad por kit', '4');
    await tapAndSettle(tester, find.text('Guardar'));

    expect(sent('PUT', '/generic-products/5/kit-components'), {
      'components': [
        {
          'component_generic_id': 9,
          'quantity_per_kit': 4,
          'sort_order': 0,
          'notes': 'Estéril',
        },
      ],
    });
    expect(find.text('Receta guardada.'), findsOneWidget);
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openCatalog(tester, tallScreen: false);
    await tapAndSettle(tester, find.text('Gasa estéril 10x10'));
    await tapAndSettle(tester, find.text('Asignar presentación'));

    expect(tester.takeException(), isNull);
  });
}
