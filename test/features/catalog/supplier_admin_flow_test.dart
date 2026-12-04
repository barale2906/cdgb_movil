import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/catalog_stubs.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _read = ['generic-products.ver', 'proveedores.ver'];
const List<String> _all = [
  ..._read,
  'proveedores.crear',
  'proveedores.editar',
  'proveedores.eliminar',
];
const _name = 'Proveedor Uno S.A.S.';

/// El botón del formulario, que comparte texto con el título de la pantalla.
Finder submit(String label) => find.widgetWithText(BojaniButton, label);

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> openSuppliers(
    WidgetTester tester, {
    List<String> permissions = _all,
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
    final suppliers = fixture('catalog/suppliers_list_response.json');
    harness.adapter
      ..on('GET', '/suppliers', body: suppliers)
      ..on(
        'GET',
        '/suppliers/1',
        body: envelope((suppliers['data'] as List).first),
      )
      ..on(
        'GET',
        '/suppliers/1/variants',
        body: fixture('catalog/supplier_variants_response.json'),
      )
      ..on('GET', '/generic-products/5', body: simpleProductBody());
    await harness.pump(tester);
    await tester.tap(find.text('Catálogo').last);
    await AppHarness.settle(tester);
    await tapAndSettle(tester, find.text('Proveedores'));
  }

  Future<void> openDetail(
    WidgetTester tester, {
    List<String> permissions = _all,
  }) async {
    await openSuppliers(tester, permissions: permissions);
    await tapAndSettle(tester, find.text(_name));
  }

  Future<void> choose(WidgetTester tester, String record, String option) async {
    await tapAndSettle(tester, find.byTooltip('Opciones de $record'));
    await tapAndSettle(tester, find.text(option).last);
  }

  Map<String, dynamic> sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data as Map<String, dynamic>;

  testWidgets('solo con lectura no ofrece ninguna escritura', (tester) async {
    await openSuppliers(tester, permissions: _read);
    expect(find.text('Nuevo proveedor'), findsNothing);
    expect(find.text('Incluir inactivos'), findsNothing);

    await tapAndSettle(tester, find.text(_name));

    expect(find.textContaining('Gasa estéril 10x10'), findsOneWidget);
    expect(find.text('Asignar producto'), findsNothing);
    expect(find.byTooltip('Opciones de $_name'), findsNothing);
  });

  testWidgets('crea un proveedor validando el correo', (tester) async {
    harness.adapter.on(
      'POST',
      '/suppliers',
      status: 201,
      body: envelope({'id': 1}),
    );
    await openSuppliers(tester);
    await tapAndSettle(tester, find.text('Nuevo proveedor'));
    await enterField(tester, 'Nombre', 'Insumos Tres');
    await enterField(tester, 'Correo', 'sin-arroba');
    await tapAndSettle(tester, find.text('Crear proveedor'));
    expect(find.text('Ingrese un correo válido.'), findsOneWidget);

    await enterField(tester, 'Correo', 'ventas@example.com');
    await pickOption(tester, 'Tipo de proveedor', 'Inventario');
    await tapAndSettle(tester, find.text('Crear proveedor'));

    expect(sent('POST', '/suppliers'), {
      'name': 'Insumos Tres',
      'supplier_type': 'inventory',
      'tax_id': null,
      'contact_name': null,
      'phone': null,
      'email': 'ventas@example.com',
      'address': null,
      'notes': null,
    });
    expect(find.text('Proveedor creado.'), findsOneWidget);
  });

  testWidgets('edita y desactiva conservando los datos', (tester) async {
    harness.adapter.on('PUT', '/suppliers/1', body: envelope(null));
    await openDetail(tester);
    await choose(tester, _name, 'Editar');
    await tapAndSettle(tester, find.text('Proveedor activo'));
    await tapAndSettle(tester, find.text('Guardar'));

    expect(
      sent('PUT', '/suppliers/1'),
      allOf(
        containsPair('tax_id', '900000001-1'),
        containsPair('supplier_type', 'inventory'),
        containsPair('is_active', false),
      ),
    );
  });

  testWidgets('si no se puede eliminar, explica', (tester) async {
    harness.adapter.on(
      'DELETE',
      '/suppliers/1',
      status: 409,
      body: errorBody('No se puede eliminar el proveedor: tiene órdenes.'),
    );
    await openDetail(tester);
    await choose(tester, _name, 'Eliminar');
    await tapAndSettle(tester, find.text('Eliminar proveedor').last);

    expect(find.textContaining('tiene órdenes'), findsOneWidget);
    expect(find.text('Asignar producto'), findsOneWidget);
  });

  testWidgets('cambia las condiciones de un producto', (tester) async {
    harness.adapter.on('PUT', '/suppliers/1/variants/50', body: envelope(null));
    await openDetail(tester);
    await choose(tester, 'Gasa estéril 10x10 · MarcaX', 'Editar');
    await enterField(tester, 'Referencia del proveedor', '');
    await enterField(tester, 'Precio unitario', '13000');
    await tapAndSettle(tester, find.text('Guardar'));

    expect(sent('PUT', '/suppliers/1/variants/50'), {
      'supplier_sku': null,
      'product_presentation_id': 20,
      'lead_time_days': 3,
      'unit_price': 13000.0,
      'is_preferred': true,
    });
    expect(find.text('Condiciones guardadas.'), findsOneWidget);
  });

  testWidgets('quita un producto tras confirmar', (tester) async {
    harness.adapter.on(
      'DELETE',
      '/suppliers/1/variants/50',
      body: envelope(null),
    );
    await openDetail(tester);
    await choose(
      tester,
      'Gasa estéril 10x10 · MarcaX',
      'Quitar del proveedor',
    );
    await tapAndSettle(tester, find.text('Quitar del proveedor').last);

    expect(find.text('Producto quitado.'), findsOneWidget);
  });

  testWidgets('asignar exige producto y avisa si ya tiene sus variantes', (
    tester,
  ) async {
    await openDetail(tester);
    await tapAndSettle(tester, find.text('Asignar producto'));
    await tapAndSettle(tester, submit('Asignar producto'));
    expect(find.text('Este campo es obligatorio.'), findsOneWidget);

    await tapAndSettle(tester, find.text('Elegir producto'));
    await tapAndSettle(tester, find.text('Gasa estéril 10x10').last);

    expect(find.textContaining('ya tiene todas las variantes'), findsOneWidget);
  });

  testWidgets('asigna una categoría completa', (tester) async {
    harness.adapter.on(
      'POST',
      '/suppliers/1/variants/by-category',
      body: envelope({'assigned': 4, 'skipped': 1, 'category': 'Insumos'}),
    );
    await openDetail(tester);
    await choose(tester, _name, 'Asignar por categoría');
    await pickOption(tester, 'Categoría', 'Insumos');
    await enterField(tester, 'Días de entrega', '5');
    await tapAndSettle(tester, submit('Asignar por categoría'));

    expect(
      sent('POST', '/suppliers/1/variants/by-category'),
      containsPair('lead_time_days', 5),
    );
    expect(find.text('Variantes asignadas: 4. Ya estaban: 1.'), findsOneWidget);
  });

  testWidgets('quitar una categoría pide confirmación', (tester) async {
    harness.adapter.on(
      'DELETE',
      '/suppliers/1/variants/by-category',
      body: envelope({'removed': 2, 'category': 'Insumos'}),
    );
    await openDetail(tester);
    await choose(tester, _name, 'Quitar por categoría');
    await pickOption(tester, 'Categoría', 'Insumos');
    await tapAndSettle(tester, submit('Quitar por categoría'));
    expect(
      harness.adapter.callsTo('DELETE', '/suppliers/1/variants/by-category'),
      isEmpty,
    );

    await tapAndSettle(tester, find.text('Quitar por categoría').last);

    expect(find.text('Se quitaron 2 variantes.'), findsOneWidget);
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openSuppliers(tester, tallScreen: false);
    await tapAndSettle(tester, find.text(_name));
    await choose(tester, 'Gasa estéril 10x10 · MarcaX', 'Editar');

    expect(tester.takeException(), isNull);
  });
}
