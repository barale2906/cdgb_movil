import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/features/inventory/application/available_quantity.dart';
import 'package:sga_bojanini/features/inventory/data/batch.dart';

Batch _batch(
  int id,
  double quantity, {
  BatchStatus status = BatchStatus.active,
  List<BatchLocation> locations = const [],
  int? variantId,
}) => Batch(
  id: id,
  lotNumber: 'L-$id',
  quantityAvailable: quantity,
  status: status,
  locations: locations,
  productVariantId: variantId,
);

void main() {
  group('availableQuantity', () {
    test('despacho sin lote elegido suma solo los lotes vigentes', () {
      final batches = [
        _batch(1, 10),
        _batch(2, 12.5),
        _batch(3, 5, status: BatchStatus.expired),
        _batch(4, 0, status: BatchStatus.depleted),
      ];
      expect(availableQuantity(batches, StockLimit.dispatchable), 22.5);
    });

    test('ajuste sin lote elegido también cuenta los lotes vencidos', () {
      final batches = [
        _batch(1, 10),
        _batch(2, 5, status: BatchStatus.expired),
      ];
      expect(availableQuantity(batches, StockLimit.anyBatch), 15);
    });

    test('con lote elegido usa solo su saldo', () {
      final batches = [_batch(1, 10), _batch(2, 12)];
      expect(
        availableQuantity(
          batches,
          StockLimit.dispatchable,
          selected: batches.last,
        ),
        12,
      );
    });

    test('baja puntual usa el saldo del lote en la ubicación elegida', () {
      final batch = _batch(
        1,
        10,
        locations: const [
          BatchLocation(locationId: 7, quantity: 4),
          BatchLocation(locationId: 8, quantity: 6),
        ],
      );
      expect(
        availableQuantity(
          [batch],
          StockLimit.atLocation,
          selected: batch,
          locationId: 7,
        ),
        4,
      );
      expect(
        availableQuantity(
          [batch],
          StockLimit.atLocation,
          selected: batch,
          locationId: 99,
        ),
        0,
      );
    });

    test('baja puntual sin detalle de ubicaciones usa el saldo del lote', () {
      final batch = _batch(1, 10);
      expect(
        availableQuantity(
          [batch],
          StockLimit.atLocation,
          selected: batch,
          locationId: 7,
        ),
        10,
      );
    });

    test('sin lotes o sin saldo informado no hay stock', () {
      expect(availableQuantity(const [], StockLimit.dispatchable), 0);
      expect(
        availableQuantity(
          const [],
          StockLimit.dispatchable,
          selected: const Batch(id: 1, lotNumber: 'X'),
        ),
        0,
      );
    });
  });

  group('availableQuantity descontando lo ya pedido', () {
    test('resta por lote sin bajar de cero', () {
      final batches = [_batch(1, 10), _batch(2, 12)];
      final added = {1: 4.0, 2: 20.0};
      expect(
        availableQuantity(
          batches,
          StockLimit.dispatchable,
          added: (id) => added[id] ?? 0,
        ),
        6,
      );
    });

    test('solo cuenta los lotes de la variante pedida', () {
      final batches = [
        _batch(1, 10, variantId: 50),
        _batch(2, 12, variantId: 51),
      ];
      expect(
        availableQuantity(batches, StockLimit.dispatchable, variantId: 51),
        12,
      );
    });
  });

  group('allocateFefo', () {
    test('toma del primer lote y completa con el siguiente', () {
      final batches = [_batch(1, 10), _batch(2, 12)];
      final result = allocateFefo(batches, 15)!;
      expect(result.map((a) => (a.batch.id, a.quantity)), [
        (1, 10.0),
        (2, 5.0),
      ]);
    });

    test('un lote que alcanza no toca los siguientes', () {
      final result = allocateFefo([_batch(1, 10), _batch(2, 12)], 4)!;
      expect(result.map((a) => a.batch.id), [1]);
    });

    test('descuenta lo ya pedido y salta lotes agotados o vencidos', () {
      final batches = [
        _batch(1, 10),
        _batch(2, 5, status: BatchStatus.expired),
        _batch(3, 12),
      ];
      final result = allocateFefo(
        batches,
        5,
        added: (id) => id == 1 ? 10 : 0,
      )!;
      expect(result.map((a) => (a.batch.id, a.quantity)), [(3, 5.0)]);
    });

    test('devuelve null si no alcanza el saldo', () {
      expect(allocateFefo([_batch(1, 10)], 11), isNull);
    });

    test('maneja decimales sin errores de redondeo', () {
      final result = allocateFefo([_batch(1, 0.1), _batch(2, 0.2)], 0.3)!;
      expect(result.map((a) => a.quantity), [0.1, 0.2]);
    });

    test('respeta la variante pedida', () {
      final batches = [
        _batch(1, 10, variantId: 50),
        _batch(2, 12, variantId: 51),
      ];
      final result = allocateFefo(batches, 5, variantId: 51)!;
      expect(result.single.batch.id, 2);
    });
  });
}
