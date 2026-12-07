import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/purchasing/order_reception_repository.dart';
import 'package:sga_bojanini/core/purchasing/purchase_order.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Elige la orden de compra que se está recibiendo.
class EntryOrderSelector extends ConsumerWidget {
  const EntryOrderSelector({
    required this.selected,
    required this.orderId,
    required this.locked,
    required this.onChanged,
    super.key,
  });

  /// Orden vinculada, cuando ya cargó.
  final PurchaseOrder? selected;
  final int? orderId;

  /// Con productos agregados no se puede cambiar de orden.
  final bool locked;
  final ValueChanged<int?> onChanged;

  static String _label(PurchaseOrder order) => [
    order.code,
    ?order.supplier?.name,
    ?order.warehouse?.name,
  ].join(' · ');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = selected;
    if (locked) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.receptionOrder,
          helperText: l10n.receptionOrderLocked,
          helperMaxLines: 3,
        ),
        child: Text(
          current == null ? l10n.receptionNoOrder : _label(current),
        ),
      );
    }
    final pending = ref.watch(pendingReceptionProvider);
    final labels = {
      for (final order in pending.value ?? const <PurchaseOrder>[])
        order.id: _label(order),
    };
    // La orden con la que se abrió la pantalla puede no venir en el listado.
    final id = orderId;
    if (id != null) {
      labels.putIfAbsent(id, () => current == null ? '' : _label(current));
    }
    return AsyncOptionDropdown<int>(
      label: l10n.receptionOrder,
      options: id == null
          ? pending.whenData((_) => labels.keys.toList())
          : AsyncData(labels.keys.toList()),
      labelOf: (option) => labels[option]!,
      value: id,
      nullLabel: l10n.receptionNoOrder,
      emptyMessage: l10n.receptionNoPendingOrders,
      onRetry: () => ref.invalidate(pendingReceptionProvider),
      onChanged: onChanged,
    );
  }
}
