import 'package:flutter_test/flutter_test.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/features/inventory/presentation/line_drafts.dart';
import 'package:sga_bojanini/features/inventory/presentation/product_line_fields.dart';

ProductLineValue _line(
  int productId,
  double quantity, {
  int? batchId,
  int? variantId,
  int? locationId,
}) => ProductLineValue(
  product: GenericProduct(id: productId, name: 'Producto $productId'),
  batchId: batchId,
  variantId: variantId,
  locationId: locationId,
  quantity: quantity,
);

void main() {
  group('addOrMergeLines', () {
    test('agrega una línea nueva al final', () {
      final result = addOrMergeLines([_line(1, 2)], [_line(2, 3)]);
      expect(result.map((l) => l.product.id), [1, 2]);
    });

    test('unifica producto y lote iguales sumando cantidades', () {
      final result = addOrMergeLines(
        [_line(1, 2, batchId: 9), _line(2, 1)],
        [_line(1, 3, batchId: 9)],
      );
      expect(result, hasLength(2));
      expect(result.first.quantity, 5);
    });

    test('lote distinto no se unifica', () {
      final lines = [_line(1, 2, batchId: 9)];
      expect(addOrMergeLines(lines, [_line(1, 1, batchId: 8)]), hasLength(2));
    });

    test('ubicación o variante distinta no se unifica', () {
      final lines = [_line(1, 2, variantId: 5, locationId: 1)];
      expect(
        addOrMergeLines(lines, [_line(1, 1, variantId: 5, locationId: 2)]),
        hasLength(2),
      );
      expect(
        addOrMergeLines(lines, [_line(1, 1, variantId: 6, locationId: 1)]),
        hasLength(2),
      );
    });

    test('varias líneas nuevas se unifican entre sí y con las existentes', () {
      final result = addOrMergeLines(
        [_line(1, 2, batchId: 9)],
        [_line(1, 3, batchId: 9), _line(1, 4, batchId: 8)],
      );
      expect(result.map((l) => l.quantity), [5, 4]);
    });

    test('no modifica la lista original', () {
      final lines = [_line(1, 2)];
      addOrMergeLines(lines, [_line(1, 3)]);
      expect(lines.single.quantity, 2);
    });
  });

  group('quantityAlreadyAdded', () {
    final lines = [
      _line(1, 4, batchId: 9),
      _line(1, 6, batchId: 8),
      _line(1, 1),
      _line(2, 7),
    ];

    test('suma solo el producto y lote pedidos', () {
      expect(quantityAlreadyAdded(lines, 1, 9), 4);
      expect(quantityAlreadyAdded(lines, 1, 8), 6);
    });

    test('sin lote suma solo las líneas sin lote (kits)', () {
      expect(quantityAlreadyAdded(lines, 1, null), 1);
    });

    test('producto sin líneas suma cero', () {
      expect(quantityAlreadyAdded(lines, 3, 9), 0);
    });
  });
}
