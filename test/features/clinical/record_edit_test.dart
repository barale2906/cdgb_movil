import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/clinical/procedure_record.dart';
import 'package:sga_bojanini/core/network/api_response.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/form_helpers.dart';
import '../../helpers/tap_helpers.dart';
import '../../helpers/text_scale.dart';

const _record = '/patient-procedure-records/22';
const _read = 'registros_procedimientos.ver';
const _edit = 'registros_procedimientos.editar';

void main() {
  test('el registro trae sus notas', () {
    final record = ProcedureRecord.fromJson(
      fixture('clinical/record_response.json')['data'] as Json,
    );
    expect(record.notes, 'Control en 8 días');
  });

  group('pantalla', () {
    late AppHarness harness;

    setUp(() => harness = AppHarness(now: DateTime.utc(2026, 12, 3, 15)));

    Future<void> openRecord(
      WidgetTester tester, {
      List<String> permissions = const [_read, _edit],
      bool tallScreen = true,
    }) async {
      if (tallScreen) useTallScreen(tester, height: 4000);
      harness
        ..stubSignedInUser(
          permissions: permissions,
          menu: 'auth/menu_clinical_response.json',
        )
        ..storeSession();
      harness.adapter
        ..on(
          'GET',
          '/patient-procedure-records',
          body: fixture('clinical/records_response.json'),
        )
        ..on('GET', _record, body: fixture('clinical/record_response.json'))
        ..on('PUT', _record, body: fixture('clinical/record_response.json'))
        ..on(
          'GET',
          '/medical-services/search',
          body: fixture('clinical/procedures_response.json'),
        );
      await harness.pump(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Más'),
        ),
      );
      await AppHarness.settle(tester);
      await tester.tap(find.text('Registros clínicos').last);
      await AppHarness.settle(tester);
      await tapAndSettle(tester, find.text('Consulta dermatología'));
    }

    Future<void> openForm(WidgetTester tester) async {
      await openRecord(tester);
      await tapAndSettle(tester, find.text('Editar registro'));
    }

    Map<String, dynamic> sent() =>
        harness.adapter.callsTo('PUT', _record).single.data
            as Map<String, dynamic>;

    testWidgets('sin el permiso no se puede editar', (tester) async {
      await openRecord(tester, permissions: [_read]);
      expect(find.text('Editar registro'), findsNothing);
    });

    testWidgets('guarda los cambios y no toca las notas', (tester) async {
      await openForm(tester);
      await enterField(tester, 'Cantidad', '2,5');
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent(), {
        'medical_service_id': 4,
        'patient_external_id': 'P00002',
        'patient_document': '1000000002',
        'patient_first_name': 'Luis',
        'patient_last_name': 'Ramírez',
        'quantity': 2.5,
        'unit_price': 150000,
        'service_date': '2026-11-23',
        'is_active': true,
      });
      expect(find.text('Registro actualizado.'), findsOneWidget);
    });

    testWidgets('si se borran las notas, se envían vacías', (tester) async {
      await openForm(tester);
      await enterField(tester, 'Notas (opcional)', '');
      await tapAndSettle(tester, find.text('Guardar'));

      expect(sent(), containsPair('notes', null));
    });

    testWidgets('cambia el procedimiento sin alterar el valor', (tester) async {
      await openForm(tester);
      await tapAndSettle(tester, find.text('Cambiar procedimiento'));
      await tester.enterText(find.byType(TextField).last, 'cur');
      await tester.pump(const Duration(seconds: 1));
      await AppHarness.settle(tester);
      await tapAndSettle(tester, find.text('Curaciones simples'));
      await tapAndSettle(tester, find.text('Guardar'));

      expect(
        sent(),
        allOf(
          containsPair('medical_service_id', 3),
          containsPair('unit_price', 150000),
        ),
      );
    });

    testWidgets('la cantidad debe ser mayor que cero', (tester) async {
      await openForm(tester);
      await enterField(tester, 'Cantidad', '0');
      await tapAndSettle(tester, find.text('Guardar'));

      expect(find.text('La cantidad debe ser mayor a cero.'), findsOneWidget);
      expect(harness.adapter.callsTo('PUT', _record), isEmpty);
    });

    testWidgets('con texto al 200 % no se corta nada', (tester) async {
      phoneWithDoubleText(tester);
      await openRecord(tester, tallScreen: false);
      await tester.scrollUntilVisible(
        find.text('Editar registro'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tapAndSettle(tester, find.text('Editar registro'));

      expect(tester.takeException(), isNull);
    });
  });
}
