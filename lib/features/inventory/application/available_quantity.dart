import 'dart:math' as math;

import 'package:sga_bojanini/features/inventory/data/batch.dart';

/// Cómo se limita la cantidad de una línea según el stock del almacén.
enum StockLimit {
  /// Sin límite (entradas, devoluciones).
  none,

  /// Solo lotes vigentes: salidas y traslados.
  dispatchable,

  /// Cualquier lote con saldo, incluso vencido: ajustes negativos.
  anyBatch,

  /// Saldo del lote en la ubicación elegida: bajas puntuales (pérdidas).
  atLocation,
}

/// Cantidad ya pedida de un lote en las líneas agregadas.
typedef AddedInBatch = double Function(int batchId);

/// Parte de una cantidad que sale de un lote.
class BatchAllocation {
  const BatchAllocation(this.batch, this.quantity);

  final Batch batch;
  final double quantity;
}

/// Cantidad disponible: el saldo del lote elegido o, si el lote lo escoge el
/// sistema (primero en vencer), la suma de los lotes que aplican según
/// [limit]. Con [added] se descuenta lo ya pedido de cada lote y [variantId]
/// limita los lotes a los de esa variante.
double availableQuantity(
  List<Batch> batches,
  StockLimit limit, {
  Batch? selected,
  int? locationId,
  int? variantId,
  AddedInBatch? added,
}) {
  double remaining(Batch batch, double quantity) =>
      math.max(quantity - (added?.call(batch.id) ?? 0), 0);
  if (selected != null) {
    return remaining(selected, _batchQuantity(selected, limit, locationId));
  }
  final eligible = batches.where(
    (batch) =>
        _matchesVariant(batch, variantId) &&
        (limit != StockLimit.dispatchable ||
            batch.status == BatchStatus.active),
  );
  return eligible.fold<double>(
    0,
    (sum, batch) => sum + remaining(batch, batch.freeQuantity),
  );
}

/// Reparte [quantity] entre los lotes vigentes en el orden recibido (el
/// servidor los entrega primero en vencer), como lo hace el backend. `null`
/// si no alcanza el saldo.
List<BatchAllocation>? allocateFefo(
  List<Batch> batches,
  double quantity, {
  int? variantId,
  AddedInBatch? added,
}) {
  final allocations = <BatchAllocation>[];
  var pending = _round(quantity);
  for (final batch in batches) {
    if (pending <= 0) break;
    if (batch.status != BatchStatus.active ||
        !_matchesVariant(batch, variantId)) {
      continue;
    }
    final free = _round(
      math.max(batch.freeQuantity - (added?.call(batch.id) ?? 0), 0),
    );
    final take = math.min(pending, free);
    if (take <= 0) continue;
    allocations.add(BatchAllocation(batch, take));
    pending = _round(pending - take);
  }
  return pending > 0 ? null : allocations;
}

bool _matchesVariant(Batch batch, int? variantId) =>
    variantId == null ||
    batch.productVariantId == null ||
    batch.productVariantId == variantId;

/// El backend trabaja con 3 decimales.
double _round(double value) => (value * 1000).roundToDouble() / 1000;

double _batchQuantity(Batch batch, StockLimit limit, int? locationId) {
  if (limit == StockLimit.atLocation &&
      locationId != null &&
      batch.locations.isNotEmpty) {
    final atLocation = batch.locations
        .where((location) => location.locationId == locationId)
        .fold<double>(0, (sum, location) => sum + (location.quantity ?? 0));
    // Lo apartado se descuenta del almacén, no de una ubicación concreta.
    return batch.quantityFree == null
        ? atLocation
        : math.min(atLocation, batch.freeQuantity);
  }
  return batch.freeQuantity;
}
