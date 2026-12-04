import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/features/inventory/data/movement_document.dart';
import 'package:sga_bojanini/features/inventory/presentation/inventory_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Abre un movimiento del historial: su comprobante o, si no tiene (ajustes,
/// bajas, devoluciones), sus datos.
void openMovement(BuildContext context, MovementLine line) {
  final documentId = line.movementDocumentId;
  if (documentId != null) {
    unawaited(context.push('/inventory/documents/$documentId'));
    return;
  }
  unawaited(
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _MovementDetail(line: line),
    ),
  );
}

class _MovementDetail extends StatelessWidget {
  const _MovementDetail({required this.line});

  final MovementLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = line.movementDate ?? line.createdAt;
    final expiry = line.batchExpirationDate;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            movementTypeLabel(l10n, line.movementType),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          InfoRow(label: l10n.movementProduct, value: line.productName),
          InfoRow(label: l10n.movementBrand, value: line.variantLabBrand),
          InfoRow(label: l10n.movementLot, value: line.batchLotNumber),
          InfoRow(
            label: l10n.movementExpiry,
            value: expiry == null ? null : AppFormat.date(expiry),
          ),
          InfoRow(
            label: l10n.movementQuantity,
            value: AppFormat.decimal(line.quantity ?? 0, maxDecimals: 3),
          ),
          InfoRow(
            label: l10n.movementDate,
            value: date == null ? null : AppFormat.date(date),
          ),
          InfoRow(label: l10n.movementUser, value: line.userName),
          InfoRow(label: l10n.movementReason, value: line.reason),
          if (line.notes != line.reason)
            InfoRow(label: l10n.movementNotes, value: line.notes),
        ],
      ),
    );
  }
}
