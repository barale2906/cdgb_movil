import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/catalog_stubs.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _read = ['generic-products.ver'];
const List<String> _all = [
  ..._read,
  'generic-products.crear',
  'generic-products.editar',
  'generic-products.eliminar',
  'product-variants.ver',
  'product-variants.crear',
  'product-variants.editar',
  'product-variants.eliminar',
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

  Future<void> openDetail(
    WidgetTester tester, {
    List<String> permissions = _all,
    Map<String, dynamic>? detail,
  }) async {
    await openCatalog(tester, permissions: permissions, detail: detail);
    await tapAndSettle(tester, find.text('Gasa estéril 10x10'));
  }

  Future<void> choose(WidgetTester tester, String record, String option) async {
    await tapAndSettle(tester, find.byTooltip('Opciones de $record'));
    await tapAndSettle(tester, find.text(option).last);
  }

  Map<String, dynamic> sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data as Map<String, dynamic>;

  testWidgets('solo con lectura no ofrece ninguna escritura', (tester) async {
    await openCatalog(tester, permissions: _read);
    expect(find.text('Nuevo producto'), findsNothing);
    expect(find.text('Incluir inactivos'), findsNothing);

    await tapAndSettle(tester, find.text('Gasa estéril 10x10'));

    expect(find.text('Agregar variante'), findsNothing);
    expect(find.byTooltip('Opciones de Gasa estéril 10x10'), findsNothing);
    expect(find.byTooltip('Opciones de MarcaX'), findsNothing);
  });

  testWidgets('incluir inactivos pide el listado completo', (tester) async {
    await openCatalog(tester);

    await tapAndSettle(tester, find.text('Incluir inactivos'));

    expect(
      harness.adapter.callsTo('GET', '/generic-products').last.queryParameters,
      isEmpty,
    );
  });

  group('productos', () {
    testWidgets('crea un producto simple y abre su ficha', (tester) async {
      harness.adapter.on(
        'POST',
        '/generic-products',
        status: 201,
        body: envelope({'id': 5}),
      );
      await openCatalog(tester);
      await tapAndSettle(tester, find.text('Nuevo producto'));
      await tapAndSettle(tester, find.text('Crear producto'));
      expect(find.text('Este campo es obligatorio.'), findsNWidgets(3));

      await enterField(tester, 'Nombre', 'Guante');
      await pickOption(tester, 'Categoría', 'Insumos');
      await pickOption(tester, 'Unidad base', 'Unidad (UND)');
      await pickOption(tester, 'Clasificación', 'Medicamento');
      await enterField(tester, 'Concentración', '5 %');
      await enterField(tester, 'Mínimo', '10');
      await enterField(tester, 'Máximo', '4');
      await tapAndSettle(tester, find.text('Crear producto'));
      expect(
        find.text('El máximo no puede ser menor que el mínimo.'),
        findsOneWidget,
      );

      await enterField(tester, 'Máximo', '40');
      await tapAndSettle(tester, find.text('Crear producto'));

      expect(
        sent('POST', '/generic-products'),
        allOf([
          containsPair('product_type', 'simple'),
          containsPair('name', 'Guante'),
          containsPair('category_id', 1),
          containsPair('base_unit_id', 7),
          containsPair('classification_id', 3),
          containsPair('concentration', '5 %'),
          containsPair('min_stock', 10),
          containsPair('max_stock', 40),
          isNot(contains('components')),
        ]),
      );
      expect(find.text('Producto creado.'), findsOneWidget);
      expect(find.text('Agregar variante'), findsOneWidget);
    });

    testWidgets('un kit exige componentes y los envía', (tester) async {
      harness.adapter.on(
        'POST',
        '/generic-products',
        status: 201,
        body: envelope({'id': 5}),
      );
      await openCatalog(tester);
      await tapAndSettle(tester, find.text('Nuevo producto'));
      await tapAndSettle(tester, find.text('Kit'));
      await enterField(tester, 'Nombre', 'Kit curación');
      await pickOption(tester, 'Categoría', 'Insumos');
      await pickOption(tester, 'Unidad base', 'Unidad (UND)');
      await tapAndSettle(tester, find.text('Crear producto'));
      expect(find.text('Agregue al menos un componente.'), findsOneWidget);

      await tapAndSettle(tester, find.text('Agregar componente'));
      await tapAndSettle(tester, find.text('Gasa estéril 10x10').last);
      await enterField(tester, 'Cantidad por kit', '3');
      await tapAndSettle(tester, find.text('Crear producto'));

      expect(sent('POST', '/generic-products')['components'], [
        {
          'component_generic_id': 5,
          'quantity_per_kit': 3,
          'sort_order': 0,
          'notes': null,
        },
      ]);
    });

    testWidgets('al editar envía todos los datos y el estado', (tester) async {
      harness.adapter.on('PUT', '/generic-products/5', body: envelope(null));
      await openDetail(tester);
      await choose(tester, 'Gasa estéril 10x10', 'Editar');

      await tapAndSettle(tester, find.text('Producto activo'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(
        sent('PUT', '/generic-products/5'),
        allOf([
          containsPair('category_id', 3),
          containsPair('base_unit_id', 1),
          containsPair('classification_id', 2),
          containsPair('description', 'Gasa de algodón'),
          containsPair('volume_cm3', 12.5),
          containsPair('weight_kg', 0.05),
          containsPair('reorder_point', 20),
          containsPair('reorder_quantity', 100),
          containsPair('min_stock', 10),
          containsPair('max_stock', 0),
          containsPair('is_active', false),
        ]),
      );
      expect(find.text('Producto actualizado.'), findsOneWidget);
    });

    testWidgets('si no se puede eliminar, explica y se queda', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/generic-products/5',
        status: 409,
        body: errorBody('No se puede eliminar el producto: tiene existencias.'),
      );
      await openDetail(tester);
      await choose(tester, 'Gasa estéril 10x10', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar producto').last);

      expect(find.textContaining('tiene existencias'), findsOneWidget);
      expect(find.text('Agregar variante'), findsOneWidget);
    });

    testWidgets('al eliminar vuelve a la lista', (tester) async {
      harness.adapter.on('DELETE', '/generic-products/5', body: envelope(null));
      await openDetail(tester);
      await choose(tester, 'Gasa estéril 10x10', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar producto').last);

      expect(find.text('Producto eliminado.'), findsOneWidget);
      expect(find.text('Nuevo producto'), findsOneWidget);
    });
  });

  group('variantes y registros', () {
    testWidgets('agrega una variante', (tester) async {
      harness.adapter.on(
        'POST',
        '/generic-products/5/variants',
        status: 201,
        body: envelope(null),
      );
      await openDetail(tester);
      await tapAndSettle(tester, find.text('Agregar variante'));
      await enterField(tester, 'Marca', 'Acme');
      await tapAndSettle(tester, find.text('Crear variante'));

      expect(
        sent('POST', '/generic-products/5/variants'),
        allOf(
          containsPair('lab_brand', 'Acme'),
          isNot(contains('is_active')),
        ),
      );
      expect(find.text('Variante creada.'), findsOneWidget);
    });

    testWidgets('edita una variante conservando sus datos', (tester) async {
      harness.adapter.on(
        'PUT',
        '/generic-products/5/variants/50',
        body: envelope(null),
      );
      await openDetail(tester);
      await choose(tester, 'MarcaX', 'Editar');
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/generic-products/5/variants/50'), {
        'lab_brand': 'MarcaX',
        'brand_sku': 'MX-10',
        'commercial_presentation': 'Caja x 100',
        'serie_reference': null,
        'useful_life': '5 años',
        'risk_level': 'I',
        'is_active': true,
      });
    });

    testWidgets('elimina una variante', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/generic-products/5/variants/50',
        body: envelope(null),
      );
      await openDetail(tester);
      await choose(tester, 'MarcaX', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar variante').last);

      expect(find.text('Variante eliminada.'), findsOneWidget);
    });

    testWidgets('edita un registro sanitario', (tester) async {
      harness.adapter.on(
        'PUT',
        '/variants/50/sanitary-registrations/7',
        body: envelope(null),
      );
      await openDetail(tester);
      await choose(tester, 'INVIMA 2024DM-0001', 'Editar');
      await tapAndSettle(tester, find.text('Registro activo'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/variants/50/sanitary-registrations/7'), {
        'registration_number': 'INVIMA 2024DM-0001',
        'expiry_date': '2027-05-01',
        'is_active': false,
      });
    });

    testWidgets('un registro nuevo exige número y vencimiento', (
      tester,
    ) async {
      await openDetail(tester);
      await choose(tester, 'MarcaX', 'Agregar registro sanitario');
      await tapAndSettle(tester, find.text('Guardar registro'));

      expect(find.text('Este campo es obligatorio.'), findsNWidgets(2));
    });

    testWidgets('elimina un registro sanitario', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/variants/50/sanitary-registrations/8',
        body: envelope(null),
      );
      await openDetail(tester);
      await choose(tester, 'INVIMA 2019DM-0009', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar registro').last);

      expect(find.text('Registro sanitario eliminado.'), findsOneWidget);
    });
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openCatalog(tester, tallScreen: false);
    await tapAndSettle(tester, find.text('Gasa estéril 10x10'));
    await choose(tester, 'MarcaX', 'Editar');

    expect(tester.takeException(), isNull);
  });
}
