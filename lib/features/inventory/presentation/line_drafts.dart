import 'package:sga_bojanini/features/inventory/presentation/product_line_fields.dart';

/// Cantidad ya agregada a la lista de un producto en un lote (o sin lote, en
/// los kits).
double quantityAlreadyAdded(
  Iterable<ProductLineValue> lines,
  int productId,
  int? batchId,
) => lines
    .where((line) => line.product.id == productId && line.batchId == batchId)
    .fold<double>(0, (sum, line) => sum + (line.quantity ?? 0));

/// Agrega [newLines] a [lines]; las que repiten producto, variante, lote y
/// ubicación de una existente se unifican sumando las cantidades.
List<ProductLineValue> addOrMergeLines(
  List<ProductLineValue> lines,
  Iterable<ProductLineValue> newLines,
) {
  final result = [...lines];
  for (final line in newLines) {
    final index = result.indexWhere((existing) => existing.sameLineAs(line));
    if (index < 0) {
      result.add(line);
    } else {
      result[index] = result[index].withQuantity(
        (result[index].quantity ?? 0) + (line.quantity ?? 0),
      );
    }
  }
  return result;
}
