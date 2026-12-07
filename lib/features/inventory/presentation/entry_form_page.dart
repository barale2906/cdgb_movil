import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/purchasing/order_reception.dart';
import 'package:sga_bojanini/core/purchasing/order_reception_repository.dart';
import 'package:sga_bojanini/core/purchasing/purchase_order.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/core/warehouse/active_warehouse.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/inline_error.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/inventory/application/movement_controller.dart';
import 'package:sga_bojanini/features/inventory/data/movement_requests.dart';
import 'package:sga_bojanini/features/inventory/presentation/entry_cost_center_field.dart';
import 'package:sga_bojanini/features/inventory/presentation/entry_line_fields.dart';
import 'package:sga_bojanini/features/inventory/presentation/entry_order_items.dart';
import 'package:sga_bojanini/features/inventory/presentation/entry_order_selector.dart';
import 'package:sga_bojanini/features/inventory/presentation/entry_reception_dialog.dart';
import 'package:sga_bojanini/features/inventory/presentation/movement_form_shell.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Entrada de mercancía: se confirma sola (no lleva firma). Puede recibir una
/// orden de compra, total o parcialmente.
class EntryFormPage extends ConsumerStatefulWidget {
  const EntryFormPage({super.key, this.orderId});

  /// Orden de compra con la que se abre la entrada.
  final int? orderId;

  @override
  ConsumerState<EntryFormPage> createState() => _EntryFormPageState();
}

class _EntryFormPageState extends ConsumerState<EntryFormPage> {
  final _invoice = TextEditingController();
  final _temperature = TextEditingController();
  final _reason = TextEditingController();
  final _drafts = <EntryDraft>[];
  late int? _orderId = _canLinkOrders ? widget.orderId : null;

  /// Orden cuyos datos ya se precargaron en el formulario.
  PurchaseOrder? _appliedOrder;
  int? _costCenterId;
  String? _itemsError;

  /// Cambia al agregar una línea para dejar el formulario de línea en blanco.
  int _lineEpoch = 0;

  /// Tras agregar una línea, el buscador nuevo toma el foco.
  bool get _focusProduct => _lineEpoch > 0;

  bool get _canLinkOrders {
    final permissions = ref.read(permissionServiceProvider);
    return OrderReception.orderPermissions.every(permissions.can);
  }

  @override
  void dispose() {
    _invoice.dispose();
    _temperature.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _selectOrder(int? id) => setState(() {
    final previous = _appliedOrder;
    if (previous != null) {
      final autoReason = AppLocalizations.of(
        context,
      ).receptionReason(previous.code);
      if (_reason.text == autoReason) _reason.clear();
      _costCenterId = null;
    }
    _appliedOrder = null;
    _itemsError = null;
    _orderId = id;
  });

  /// Precarga motivo y centro de costo de la orden (editables).
  void _applyOrder(PurchaseOrder order) {
    if (_appliedOrder?.id == order.id || order.receivableItems.isEmpty) return;
    setState(() {
      _appliedOrder = order;
      _reason.text = AppLocalizations.of(context).receptionReason(order.code);
      _costCenterId = order.costCenter?.id;
    });
  }

  void _addDraft(EntryDraft draft) => setState(() {
    _drafts.add(draft);
    _itemsError = null;
    if (draft.orderItemId == null) _lineEpoch++;
  });

  String? _checkItems(AppLocalizations l10n) {
    if (_drafts.isEmpty) return l10n.itemsRequired;
    final needsOrderItem =
        _orderId != null && _drafts.every((d) => d.orderItemId == null);
    return needsOrderItem ? l10n.receptionNeedsOrderItem : null;
  }

  EntryRequest _request(int warehouseId) {
    String? text(TextEditingController controller) =>
        controller.text.trim().isEmpty ? null : controller.text.trim();
    return EntryRequest(
      warehouseId: warehouseId,
      costCenterId: _costCenterId,
      invoiceNumber: text(_invoice),
      entryTemperature: double.tryParse(
        _temperature.text.trim().replaceAll(',', '.'),
      ),
      reason: text(_reason),
      items: [for (final draft in _drafts) draft.item],
    );
  }

  Future<void> _submit(int warehouseId) async {
    final error = _checkItems(AppLocalizations.of(context));
    setState(() => _itemsError = error);
    if (error != null) return;
    final order = _appliedOrder;
    if (order == null) {
      await _register(warehouseId);
    } else {
      await _receive(warehouseId, order);
    }
  }

  Future<void> _register(int warehouseId) async {
    final document = await ref
        .read(movementControllerProvider.notifier)
        .entry(_request(warehouseId));
    if (document == null || !mounted) return;
    AppSnackbar.show(
      context,
      AppLocalizations.of(
        context,
      ).movementRegisteredDoc(document.documentNumber),
    );
    context.pop();
  }

  Future<void> _receive(int warehouseId, PurchaseOrder order) async {
    final result = await ref
        .read(movementControllerProvider.notifier)
        .entryForOrder(
          _request(warehouseId),
          orderId: order.id,
          lines: [
            for (final draft in _drafts)
              if (draft.orderItemId != null)
                PurchaseReceiveLine(
                  itemId: draft.orderItemId!,
                  quantityReceived: draft.orderQuantity!,
                  lotNumber: draft.item.lotNumber,
                  expirationDate: ColombiaTime.formatDate(
                    draft.item.expirationDate,
                  ),
                  locationId: draft.item.locationId,
                ),
          ],
        );
    if (result == null || !mounted) return;
    if (result.orderError == null) {
      AppSnackbar.show(
        context,
        AppLocalizations.of(
          context,
        ).receptionDone(result.document.documentNumber, order.code),
      );
    } else {
      await showOrderNotUpdated(
        context,
        ref,
        result: result,
        orderCode: order.code,
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = _orderId;
    final order = id == null ? null : ref.watch(receptionOrderProvider(id));
    if (id != null) {
      ref.listen(receptionOrderProvider(id), (_, next) {
        final loaded = next.value;
        if (loaded != null) _applyOrder(loaded);
      });
    }
    final loaded = order?.value;
    final receivable = loaded?.receivableItems.isNotEmpty ?? false;
    final active = ref.watch(activeWarehouseProvider);
    // La orden manda sobre el almacén activo; sin orden lista no hay almacén.
    final warehouseId = id == null
        ? active?.id
        : receivable
        ? loaded!.warehouseId ?? active?.id
        : null;
    final warehouseName = loaded?.warehouse?.name ?? active?.name;

    return MovementFormShell(
      title: l10n.movementEntry,
      submission: ref.watch(movementControllerProvider),
      timeoutWarning: id == null ? null : l10n.receptionTimeoutWarning,
      onSubmit: () {
        if (warehouseId != null) unawaited(_submit(warehouseId));
      },
      children: [
        if (_canLinkOrders) ...[
          EntryOrderSelector(
            selected: loaded,
            orderId: id,
            locked: _drafts.isNotEmpty,
            onChanged: _selectOrder,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (order != null && loaded == null) ...[
          if (order.hasError)
            InlineError(
              error: order.error!,
              onRetry: () => ref.invalidate(receptionOrderProvider(id!)),
            )
          else
            const LinearProgressIndicator(),
          const SizedBox(height: AppSpacing.md),
        ],
        if (loaded != null && !receivable) ...[
          AlertBanner(
            message: l10n.orderNothingPending,
            kind: StatusKind.warning,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        InputDecorator(
          decoration: InputDecoration(labelText: l10n.fieldWarehouse),
          child: Text(warehouseName ?? l10n.warehouseNone),
        ),
        const SizedBox(height: AppSpacing.md),
        EntryCostCenterField(
          value: _costCenterId,
          fromOrder: loaded?.costCenter,
          onChanged: (value) => setState(() => _costCenterId = value),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _invoice,
          decoration: InputDecoration(labelText: l10n.fieldInvoice),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _temperature,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: InputDecoration(labelText: l10n.fieldTemperature),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _reason,
          decoration: InputDecoration(labelText: l10n.fieldReasonOptional),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (receivable && warehouseId != null) ...[
          EntryOrderItems(
            key: ValueKey(loaded!.id),
            order: loaded,
            drafts: _drafts,
            warehouseId: warehouseId,
            onAdded: _addDraft,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        LinesHeader(errorText: _itemsError),
        if (id != null) Text(l10n.receptionOtherProducts),
        const SizedBox(height: AppSpacing.sm),
        if (warehouseId != null)
          EntryLineFields(
            key: ValueKey((_lineEpoch, warehouseId)),
            autofocusProduct: _focusProduct,
            warehouseId: warehouseId,
            onAdded: _addDraft,
          ),
        const SizedBox(height: AppSpacing.sm),
        for (final (index, draft) in _drafts.indexed)
          LineDraftCard(
            title: draft.productName,
            subtitle: draft.summary,
            onRemove: () => setState(() => _drafts.removeAt(index)),
          ),
      ],
    );
  }
}
