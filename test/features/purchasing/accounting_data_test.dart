import 'dart:typed_data';

import 'package:dio/dio.dart' show FormData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/files/file_picker_gateway.dart';
import 'package:sga_bojanini/core/network/no_auto_retry.dart';
import 'package:sga_bojanini/features/purchasing/data/expense_orders_repository.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/in_memory_token_store.dart';
import '../../helpers/test_container.dart';

void main() {
  late FakeHttpAdapter adapter;
  late ExpenseOrdersRepository repository;

  setUp(() async {
    adapter = FakeHttpAdapter()
      ..on(
        'POST',
        '/expense-orders/31/send-accounting',
        body: fixture('purchasing/expense_order_response.json'),
      );
    final container = ProviderContainer(
      retry: noAutoRetry,
      overrides: await baseOverrides(
        adapter: adapter,
        store: InMemoryTokenStore(),
        clock: TestClock(DateTime(2026, 12, 3)),
      ),
    );
    addTearDown(container.dispose);
    repository = container.read(expenseOrdersRepositoryProvider);
  });

  test('los destinatarios viajan como lista (recipients[])', () async {
    await repository.sendToAccounting(31, ['a@example.com', 'b@example.com']);

    final form = adapter.requests.single.data as FormData;
    expect(
      [for (final field in form.fields) (field.key, field.value)],
      [('recipients[]', 'a@example.com'), ('recipients[]', 'b@example.com')],
    );
  });

  test('los adjuntos viajan como attachments[] con su nombre', () async {
    await repository.sendToAccounting(
      31,
      ['a@example.com'],
      attachments: [
        PickedFile(name: 'factura.pdf', bytes: Uint8List(3)),
        PickedFile(name: 'soporte.xlsx', bytes: Uint8List(4)),
      ],
    );

    final form = adapter.requests.single.data as FormData;
    expect(
      [for (final file in form.files) (file.key, file.value.filename)],
      [('attachments[]', 'factura.pdf'), ('attachments[]', 'soporte.xlsx')],
    );
  });

  test('crea un proveedor de gastos', () async {
    adapter.on(
      'POST',
      '/expense-orders/supplier',
      status: 201,
      body: envelope({'id': 9, 'name': 'Aseo', 'supplier_type': 'expense'}),
    );

    final supplier = await repository.createSupplier(
      const ExpenseSupplierDraft(name: 'Aseo', email: 'a@example.com'),
    );

    expect((supplier.id, supplier.supplierType), (9, 'expense'));
    expect(adapter.requests.single.data, containsPair('tax_id', null));
  });
}
