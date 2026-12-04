import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _read = [
  'centros_costo.ver',
  'servicios_medicos.ver',
  'procedimientos.ver',
  'plantillas_clinicas.ver',
];
const List<String> _all = [
  ..._read,
  'centros_costo.crear',
  'centros_costo.editar',
  'centros_costo.eliminar',
  'servicios_medicos.crear',
  'servicios_medicos.editar',
  'servicios_medicos.eliminar',
  'procedimientos.crear',
  'procedimientos.editar',
  'procedimientos.eliminar',
  'plantillas_clinicas.crear',
  'plantillas_clinicas.editar',
  'plantillas_clinicas.eliminar',
];

void main() {
  late AppHarness harness;

  setUp(() => harness = AppHarness());

  Future<void> openSection(
    WidgetTester tester, {
    List<String> permissions = _all,
    bool tallScreen = true,
  }) async {
    if (tallScreen) useTallScreen(tester);
    harness
      ..stubSignedInUser(
        permissions: permissions,
        menu: 'auth/menu_cost_centers_response.json',
      )
      ..storeSession();
    final templates = fixture('cost_centers/templates_response.json');
    harness.adapter
      ..on(
        'GET',
        '/cost-centers',
        body: fixture('cost_centers/cost_centers_response.json'),
      )
      ..on(
        'GET',
        '/medical-services/tree',
        body: fixture('cost_centers/service_tree_response.json'),
      )
      ..on(
        'GET',
        '/procedures/3/prices',
        body: fixture('cost_centers/procedure_prices_response.json'),
      )
      ..on('GET', '/clinical-templates', body: templates)
      ..on(
        'GET',
        '/clinical-templates/1',
        body: envelope((templates['data'] as List).first),
      );
    await harness.pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Más'),
      ),
    );
    await AppHarness.settle(tester);
    await tester.tap(find.text('Centros de costo').last);
    await AppHarness.settle(tester);
  }

  Future<void> choose(WidgetTester tester, String record, String option) async {
    await tapAndSettle(tester, find.byTooltip('Opciones de $record'));
    await tapAndSettle(tester, find.text(option).last);
  }

  Future<void> openTab(WidgetTester tester, String tab) =>
      tapAndSettle(tester, find.widgetWithText(Tab, tab));

  Future<void> openPrices(WidgetTester tester) async {
    await openTab(tester, 'Servicios');
    await tapAndSettle(tester, find.text('Urgencias'));
    await tapAndSettle(tester, find.text('Curaciones simples'));
  }

  Map<String, dynamic> sent(String method, String path) =>
      harness.adapter.callsTo(method, path).single.data as Map<String, dynamic>;

  testWidgets('solo con lectura no ofrece ninguna escritura', (tester) async {
    await openSection(tester, permissions: _read);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byTooltip('Opciones de Farmacia'), findsNothing);

    await openTab(tester, 'Servicios');
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byTooltip('Opciones de Urgencias'), findsNothing);

    await openTab(tester, 'Plantillas');
    expect(find.text('Evolución de curación'), findsOneWidget);
    expect(find.byTooltip('Opciones de Evolución de curación'), findsNothing);
  });

  group('centros', () {
    testWidgets('crea un centro externo', (tester) async {
      harness.adapter.on(
        'POST',
        '/cost-centers',
        status: 201,
        body: envelope(null),
      );
      await openSection(tester);
      await tapAndSettle(tester, find.text('Nuevo centro'));
      await tapAndSettle(tester, find.text('Crear centro'));
      expect(find.text('Este campo es obligatorio.'), findsNWidgets(2));

      await enterField(tester, 'Nombre', 'Consultorios');
      await enterField(tester, 'Código', 'CONS');
      await pickOption(tester, 'Tipo', 'Externo');
      await tapAndSettle(tester, find.text('Crear centro'));

      expect(sent('POST', '/cost-centers'), {
        'code': 'CONS',
        'name': 'Consultorios',
        'type': 'external',
        'description': null,
        'is_active': true,
      });
      expect(find.text('Centro de costo creado.'), findsOneWidget);
    });

    testWidgets('al editar conserva lo que no se tocó', (tester) async {
      harness.adapter.on('PUT', '/cost-centers/2', body: envelope(null));
      await openSection(tester);
      await choose(tester, 'Pacientes externos', 'Editar');
      await tapAndSettle(tester, find.text('Centro activo'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/cost-centers/2'), {
        'code': 'PAC',
        'name': 'Pacientes externos',
        'type': 'external',
        'description': 'Salidas a paciente',
        'is_active': false,
      });
    });

    testWidgets('si está en uso explica por qué no se elimina', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/cost-centers/1',
        status: 409,
        body: errorBody('Tiene movimientos de inventario.'),
      );
      await openSection(tester);
      await choose(tester, 'Farmacia', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar centro').last);

      expect(find.textContaining('movimientos de inventario'), findsOneWidget);
      expect(find.text('Farmacia'), findsOneWidget);
    });
  });

  group('servicios', () {
    testWidgets('agrega un procedimiento a un servicio', (tester) async {
      harness.adapter.on(
        'POST',
        '/medical-services',
        status: 201,
        body: envelope(null),
      );
      await openSection(tester);
      await openTab(tester, 'Servicios');
      await choose(tester, 'Urgencias', 'Agregar procedimiento');
      await enterField(tester, 'Nombre', 'Lavado');
      await enterField(tester, 'Código', 'LAV');
      await tapAndSettle(tester, find.text('Crear procedimiento'));

      expect(
        sent('POST', '/medical-services'),
        allOf([
          containsPair('type', 'procedure'),
          containsPair('parent_id', 1),
          containsPair('code', 'LAV'),
          containsPair('external_code', null),
        ]),
      );
      expect(find.text('Procedimiento creado.'), findsOneWidget);
    });

    testWidgets('crea un servicio sin padre', (tester) async {
      harness.adapter.on(
        'POST',
        '/medical-services',
        status: 201,
        body: envelope(null),
      );
      await openSection(tester);
      await openTab(tester, 'Servicios');
      await tapAndSettle(tester, find.text('Nuevo servicio'));
      await enterField(tester, 'Nombre', 'Cirugía');
      await enterField(tester, 'Código', 'CIR');
      await tapAndSettle(tester, find.text('Crear servicio'));

      expect(
        sent('POST', '/medical-services'),
        allOf(
          containsPair('type', 'service'),
          containsPair('parent_id', null),
        ),
      );
    });

    testWidgets('edita un procedimiento sin cambiarle el tipo', (tester) async {
      harness.adapter.on('PUT', '/medical-services/5', body: envelope(null));
      await openSection(tester);
      await openTab(tester, 'Servicios');
      await tapAndSettle(tester, find.text('Urgencias'));
      await choose(tester, 'Sutura simple', 'Editar');
      await tapAndSettle(tester, find.text('Guardar'));

      expect(
        sent('PUT', '/medical-services/5'),
        allOf([
          containsPair('type', 'procedure'),
          containsPair('parent_id', 1),
          containsPair('name', 'Sutura simple'),
        ]),
      );
    });

    testWidgets('elimina un procedimiento', (tester) async {
      harness.adapter.on('DELETE', '/medical-services/5', body: envelope(null));
      await openSection(tester);
      await openTab(tester, 'Servicios');
      await tapAndSettle(tester, find.text('Urgencias'));
      await choose(tester, 'Sutura simple', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar procedimiento').last);

      expect(find.text('Procedimiento eliminado.'), findsOneWidget);
    });

    testWidgets('incluir inactivos pide el árbol completo', (tester) async {
      await openSection(tester);
      await openTab(tester, 'Servicios');
      await tapAndSettle(tester, find.text('Incluir inactivos'));

      expect(
        harness.adapter
            .callsTo('GET', '/medical-services/tree')
            .last
            .queryParameters,
        isEmpty,
      );
    });
  });

  group('tarifas', () {
    testWidgets('una nueva exige valor y fecha inicial', (tester) async {
      harness.adapter.on(
        'POST',
        '/procedures/3/prices',
        status: 201,
        body: envelope(null),
      );
      await openSection(tester);
      await openPrices(tester);
      await tapAndSettle(tester, find.text('Nueva tarifa'));
      await tapAndSettle(tester, find.text('Crear tarifa'));
      expect(find.text('Este campo es obligatorio.'), findsNWidgets(2));

      await enterField(tester, 'Valor unitario', '60000');
      await tapAndSettle(
        tester,
        find.widgetWithText(InputDecorator, 'Vigente desde'),
      );
      await tapAndSettle(tester, find.text('ACEPTAR'));
      await tapAndSettle(tester, find.text('Crear tarifa'));

      expect(
        sent('POST', '/procedures/3/prices'),
        allOf([
          containsPair('unit_price', 60000),
          containsPair('effective_to', null),
          contains('effective_from'),
        ]),
      );
      expect(find.text('Tarifa creada.'), findsOneWidget);
    });

    testWidgets('al editar conserva las fechas', (tester) async {
      harness.adapter.on(
        'PUT',
        '/procedures/3/prices/7',
        body: envelope(null),
      );
      await openSection(tester);
      await openPrices(tester);
      await choose(tester, r'$45.000', 'Editar');
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/procedures/3/prices/7'), {
        'unit_price': 45000,
        'effective_from': '2025-01-01',
        'effective_to': '2025-12-31',
        'notes': null,
        'is_active': true,
      });
    });

    testWidgets('elimina una tarifa', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/procedures/3/prices/7',
        body: envelope(null),
      );
      await openSection(tester);
      await openPrices(tester);
      await choose(tester, r'$45.000', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar tarifa').last);

      expect(find.text('Tarifa eliminada.'), findsOneWidget);
    });
  });

  group('plantillas', () {
    testWidgets('crea una plantilla en párrafos', (tester) async {
      harness.adapter.on(
        'POST',
        '/clinical-templates',
        status: 201,
        body: envelope(null),
      );
      await openSection(tester);
      await openTab(tester, 'Plantillas');
      await tapAndSettle(tester, find.text('Nueva plantilla'));
      await pickOption(
        tester,
        'Servicio o procedimiento',
        'Urgencias › Sutura simple',
      );
      await enterField(tester, 'Título', 'Sutura');
      await enterField(tester, 'Texto de la plantilla', 'Uno\nDos');
      await tapAndSettle(tester, find.text('Crear plantilla'));

      expect(sent('POST', '/clinical-templates'), {
        'medical_service_id': 5,
        'title': 'Sutura',
        'content': '<p>Uno</p><p>Dos</p>',
      });
    });

    testWidgets('sin cambiar el texto conserva el formato del web', (
      tester,
    ) async {
      harness.adapter.on('PUT', '/clinical-templates/1', body: envelope(null));
      await openSection(tester);
      await openTab(tester, 'Plantillas');
      await tapAndSettle(tester, find.text('Evolución de curación'));
      await tapAndSettle(tester, find.text('Plantilla activa'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent('PUT', '/clinical-templates/1'), {
        'title': 'Evolución de curación',
        'content': '<p><strong>Herida</strong> limpia.</p>',
        'is_active': false,
      });
    });

    testWidgets('elimina una plantilla', (tester) async {
      harness.adapter.on(
        'DELETE',
        '/clinical-templates/2',
        body: envelope(null),
      );
      await openSection(tester);
      await openTab(tester, 'Plantillas');
      await choose(tester, 'Evolución de sutura', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar plantilla').last);

      expect(find.text('Plantilla eliminada.'), findsOneWidget);
    });
  });

  testWidgets('con texto al 200 % no se corta nada', (tester) async {
    phoneWithDoubleText(tester);
    await openSection(tester, tallScreen: false);
    await openPrices(tester);

    expect(tester.takeException(), isNull);
  });
}
