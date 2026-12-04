import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/access/role.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow_repository.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const List<String> _view = ['ordenes_compra.ver', 'almacenes.ver'];
const List<String> _manage = [..._view, 'ordenes_compra.aprobar', 'roles.ver'];

List<ApprovalFlow> _flows() => [
  for (final json
      in fixture('purchasing/approval_flows_response.json')['data'] as List)
    ApprovalFlow.fromJson(json as Map<String, dynamic>),
];

void main() {
  group('datos', () {
    test('lee condiciones, pasos y roles', () {
      expect(_flows().first.minimumAmount, isNull);
      expect(_flows().last.minimumAmount, 1000000);
      expect(_flows().last.steps.single.isRequired, isFalse);
      final role = Role.fromJson(
        (fixture('purchasing/roles_response.json')['data'] as List).first
            as Map<String, dynamic>,
      );
      expect((role.name, role.usersCount), ('super_administrador', 1));
    });

    test('una condición vacía como lista no rompe', () {
      final flow = ApprovalFlow.fromJson({
        'id': 3,
        'name': 'x',
        'entity_type': 'purchase_order',
        'conditions': <Object>[],
      });

      expect(flow.conditions, isEmpty);
    });

    test('desactivar conserva pasos y condiciones', () {
      final json = ApprovalFlowDraft.from(
        _flows().last,
        isActive: false,
      ).toJson();

      expect(json['conditions'], {'amount_gte': 1000000.0, 'note': 'gerencia'});
      expect(json['steps'], [
        {'step_order': 1, 'role_id': 2, 'is_required': false},
      ]);
    });

    test('sin monto mínimo no queda la condición', () {
      const draft = ApprovalFlowDraft(
        name: 'x',
        steps: [],
        otherConditions: {'amount_gte': 5},
      );

      expect(draft.toJson()['conditions'], isNull);
    });
  });

  group('pantallas', () {
    late AppHarness harness;

    setUp(() => harness = AppHarness(initialPrefs: {'active_warehouse_id': 1}));

    Future<void> openApprovals(
      WidgetTester tester, {
      List<String> permissions = _manage,
      bool tallScreen = true,
    }) async {
      if (tallScreen) useTallScreen(tester);
      harness
        ..stubSignedInUser(permissions: permissions)
        ..stubPurchasingReads()
        ..storeSession();
      harness.adapter
        ..on(
          'GET',
          '/approval-flows',
          body: fixture('purchasing/approval_flows_response.json'),
        )
        ..on(
          'GET',
          '/approval-flows/2',
          body: envelope(
            (fixture('purchasing/approval_flows_response.json')['data'] as List)
                .last,
          ),
        )
        ..on('GET', '/roles', body: fixture('purchasing/roles_response.json'));
      await harness.pump(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Compras'),
        ),
      );
      await AppHarness.settle(tester);
      await tester.ensureVisible(find.widgetWithText(Tab, 'Aprobaciones'));
      await AppHarness.settle(tester);
      await tapAndSettle(tester, find.widgetWithText(Tab, 'Aprobaciones'));
    }

    Future<void> choose(
      WidgetTester tester,
      String record,
      String option,
    ) async {
      await tapAndSettle(tester, find.byTooltip('Opciones de $record'));
      await tapAndSettle(tester, find.text(option).last);
    }

    Map<String, dynamic> sent(String method, String path) =>
        harness.adapter.callsTo(method, path).single.data
            as Map<String, dynamic>;

    testWidgets('solo con lectura se ven sin acciones', (tester) async {
      await openApprovals(tester, permissions: _view);

      expect(find.text('Para órdenes de cualquier monto'), findsOneWidget);
      expect(find.text('1. compras · Opcional'), findsOneWidget);
      expect(find.text('Nuevo flujo'), findsNothing);
      expect(find.byTooltip('Opciones de Montos altos'), findsNothing);
    });

    testWidgets('crea un flujo con sus pasos', (tester) async {
      harness.adapter.on(
        'POST',
        '/approval-flows',
        status: 201,
        body: envelope(null),
      );
      await openApprovals(tester);
      await tapAndSettle(tester, find.text('Nuevo flujo'));
      await tapAndSettle(tester, find.byTooltip('Quitar paso 1'));
      await enterField(tester, 'Nombre', 'Gerencia');
      await tapAndSettle(tester, find.text('Crear flujo'));
      expect(find.text('Agregue al menos un paso.'), findsOneWidget);

      await tapAndSettle(tester, find.text('Agregar paso'));
      await pickOption(tester, 'Rol que aprueba', 'compras');
      await enterField(tester, 'Monto mínimo (COP)', '500000');
      await tapAndSettle(tester, find.text('Crear flujo'));

      expect(sent('POST', '/approval-flows'), {
        'name': 'Gerencia',
        'entity_type': 'purchase_order',
        'is_active': true,
        'conditions': {'amount_gte': 500000.0},
        'steps': [
          {'step_order': 1, 'role_id': 2, 'is_required': true},
        ],
      });
      expect(find.text('Flujo creado.'), findsOneWidget);
    });

    testWidgets('si los pasos no se pueden cambiar, lo explica', (
      tester,
    ) async {
      harness.adapter.on(
        'PUT',
        '/approval-flows/2',
        status: 409,
        body: errorBody('No se pueden cambiar los pasos de un flujo usado.'),
      );
      await openApprovals(tester);
      await choose(tester, 'Montos altos', 'Editar');
      await tapAndSettle(tester, find.text('Paso obligatorio'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(find.textContaining('flujo usado'), findsOneWidget);
    });

    testWidgets('activa un flujo desde la lista', (tester) async {
      harness.adapter.on('PUT', '/approval-flows/2', body: envelope(null));
      await openApprovals(tester);
      await choose(tester, 'Montos altos', 'Activar');

      expect(sent('PUT', '/approval-flows/2'), containsPair('is_active', true));
      expect(find.text('Flujo actualizado.'), findsOneWidget);
    });

    testWidgets('elimina un flujo tras confirmar', (tester) async {
      harness.adapter.on('DELETE', '/approval-flows/2', body: envelope(null));
      await openApprovals(tester);
      await choose(tester, 'Montos altos', 'Eliminar');
      await tapAndSettle(tester, find.text('Eliminar flujo').last);

      expect(find.text('Flujo eliminado.'), findsOneWidget);
    });

    testWidgets('con texto al 200 % no se corta nada', (tester) async {
      phoneWithDoubleText(tester);
      await openApprovals(tester, tallScreen: false);
      await choose(tester, 'Aprobación estándar', 'Editar');

      expect(tester.takeException(), isNull);
    });
  });
}
