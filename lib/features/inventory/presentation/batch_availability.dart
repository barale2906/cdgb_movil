import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/inventory/application/available_quantity.dart';
import 'package:sga_bojanini/features/inventory/application/lookup_providers.dart';
import 'package:sga_bojanini/features/inventory/data/batch.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Unidades que hay de cada lote de un producto en el almacén, con el total.
/// No muestra nada mientras carga, si falla o si no hay saldo (el selector de
/// lote ya informa esos estados).
class BatchAvailability extends ConsumerWidget {
  const BatchAvailability({
    required this.query,
    required this.limit,
    this.unit,
    super.key,
  });

  final ProductBatchQuery query;

  /// Define qué lotes cuentan: en despachos solo los vigentes.
  final StockLimit limit;
  final String? unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(productBatchesProvider(query)).value;
    final batches = <Batch>[
      for (final batch in loaded ?? const <Batch>[])
        if ((batch.quantityAvailable ?? 0) > 0 &&
            (limit != StockLimit.dispatchable ||
                batch.status == BatchStatus.active))
          batch,
    ];
    if (batches.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final total = batches.fold<double>(
      0,
      (sum, batch) => sum + batch.freeQuantity,
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.batchAvailabilityTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text(
                l10n.batchAvailabilityTotal(_format(total, unit)),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final batch in batches) _BatchRow(batch: batch, unit: unit),
        ],
      ),
    );
  }
}

String _format(double quantity, String? unit) {
  final text = AppFormat.decimal(quantity, maxDecimals: 3);
  return unit == null ? text : '$text $unit';
}

class _BatchRow extends StatelessWidget {
  const _BatchRow({required this.batch, required this.unit});

  final Batch batch;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final expiration = batch.expirationDate;
    final reserved = batch.quantityReserved ?? 0;
    final detail = [
      if (batch.isExpired) l10n.batchStatusExpired,
      if (expiration != null) l10n.batchExpires(AppFormat.date(expiration)),
      if (reserved > 0) l10n.batchReserved(_format(reserved, unit)),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Semantics(
        container: true,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(batch.lotNumber, style: theme.bodyMedium),
                  if (detail.isNotEmpty) Text(detail, style: theme.bodySmall),
                ],
              ),
            ),
            Text(
              _format(batch.freeQuantity, unit),
              style: theme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}
