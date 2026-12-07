import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/purchasing/order_reception.dart';
import 'package:sga_bojanini/core/purchasing/purchase_order.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/inventory/presentation/entry_line_fields.dart';
import 'package:sga_bojanini/features/inventory/presentation/order_line_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Líneas pendientes de la orden. Al tocar una se captura su lote; se puede
/// repetir con otro lote mientras quede pendiente.
class EntryOrderItems extends StatefulWidget {
  const EntryOrderItems({
    required this.order,
    required this.drafts,
    required this.warehouseId,
    required this.onAdded,
    super.key,
  });

  final PurchaseOrder order;

  /// Productos ya agregados a la entrada: descuentan de lo pendiente.
  final List<EntryDraft> drafts;
  final int warehouseId;
  final ValueChanged<EntryDraft> onAdded;

  @override
  State<EntryOrderItems> createState() => _EntryOrderItemsState();
}

class _EntryOrderItemsState extends State<EntryOrderItems> {
  int? _openItemId;

  int _pending(PurchaseOrderItem item) => widget.drafts
      .where((draft) => draft.orderItemId == item.id)
      .fold(item.pendingUnits, (left, draft) => left - draft.orderQuantity!);

  void _add(EntryDraft draft) {
    setState(() => _openItemId = null);
    widget.onAdded(draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.receptionItemsTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final item in widget.order.receivableItems) ..._line(l10n, item),
      ],
    );
  }

  List<Widget> _line(AppLocalizations l10n, PurchaseOrderItem item) {
    final pending = _pending(item);
    final open = _openItemId == item.id && pending > 0;
    final detail = [
      ?item.presentation?.name,
      if (pending > 0)
        l10n.orderPendingQuantity(AppFormat.decimal(pending))
      else
        l10n.receptionItemComplete,
    ].join(' · ');
    return [
      Card(
        child: ListTile(
          title: Text(item.productName ?? l10n.notAvailable),
          subtitle: Text(detail),
          trailing: pending > 0
              ? Icon(open ? Icons.expand_less : Icons.add)
              : const Icon(Icons.check),
          onTap: pending > 0
              ? () => setState(() => _openItemId = open ? null : item.id)
              : null,
        ),
      ),
      if (open) ...[
        const SizedBox(height: AppSpacing.sm),
        OrderLineFields(
          key: ValueKey(item.id),
          item: item,
          pending: pending,
          warehouseId: widget.warehouseId,
          onAdded: _add,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    ];
  }
}
