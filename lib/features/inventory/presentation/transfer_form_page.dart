import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/warehouse/active_warehouse.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_summary.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/inventory/application/available_quantity.dart';
import 'package:sga_bojanini/features/inventory/application/movement_controller.dart';
import 'package:sga_bojanini/features/inventory/data/movement_requests.dart';
import 'package:sga_bojanini/features/inventory/presentation/line_drafts.dart';
import 'package:sga_bojanini/features/inventory/presentation/movement_form_shell.dart';
import 'package:sga_bojanini/features/inventory/presentation/product_line_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Traslado del almacén activo a otro; queda pendiente de firma.
class TransferFormPage extends ConsumerStatefulWidget {
  const TransferFormPage({super.key});

  @override
  ConsumerState<TransferFormPage> createState() => _TransferFormPageState();
}

class _TransferFormPageState extends ConsumerState<TransferFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  var _lines = <ProductLineValue>[];

  /// Se renueva al agregar una línea para dejar sus campos en blanco.
  var _fieldsKey = GlobalKey<ProductLineFieldsState>();

  /// Tras agregar una línea, el buscador nuevo toma el foco.
  var _focusProduct = false;
  WarehouseSummary? _destination;
  bool _itemsError = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _addLine() {
    final newLines = _fieldsKey.currentState?.validateLines();
    if (newLines == null) return;
    setState(() {
      _lines = addOrMergeLines(_lines, newLines);
      _fieldsKey = GlobalKey<ProductLineFieldsState>();
      _focusProduct = true;
      _itemsError = false;
    });
  }

  Future<void> _submit(int fromId) async {
    final l10n = AppLocalizations.of(context);
    final valid = _formKey.currentState?.validate() ?? false;
    setState(() => _itemsError = _lines.isEmpty);
    if (!valid || _lines.isEmpty) return;
    final document = await ref
        .read(movementControllerProvider.notifier)
        .transfer(
          TransferRequest(
            warehouseFromId: fromId,
            warehouseToId: _destination!.id,
            reason: _reason.text.trim().isEmpty ? null : _reason.text.trim(),
            items: [
              for (final line in _lines)
                TransferItem(
                  productVariantId: line.variantId!,
                  locationToId: line.locationId!,
                  quantity: line.quantity!,
                  batchId: line.batchId,
                ),
            ],
          ),
        );
    if (document == null || !mounted) return;
    AppSnackbar.show(
      context,
      '${l10n.movementRegisteredDoc(document.documentNumber)} '
      '${l10n.movementPendingSignNote}',
    );
    context.pushReplacement('/inventory/documents/${document.id}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final origin = ref.watch(activeWarehouseProvider);
    final destinations = ref.watch(warehousesProvider);
    final fromId = origin?.id;
    final destination = _destination;

    return MovementFormShell(
      title: l10n.movementTransfer,
      submission: ref.watch(movementControllerProvider),
      onSubmit: () {
        if (fromId != null) unawaited(_submit(fromId));
      },
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InputDecorator(
                decoration: InputDecoration(labelText: l10n.fieldWarehouse),
                child: Text(origin?.name ?? l10n.warehouseNone),
              ),
              const SizedBox(height: AppSpacing.md),
              AsyncOptionDropdown<WarehouseSummary>(
                label: l10n.fieldDestinationWarehouse,
                options: destinations.whenData(
                  (list) => [
                    for (final w in list)
                      if (w.id != fromId) w,
                  ],
                ),
                labelOf: (w) => w.name,
                value: destination,
                onRetry: () => ref.invalidate(warehousesProvider),
                onChanged: (value) => setState(() {
                  _destination = value;
                  _lines = [];
                  _fieldsKey = GlobalKey<ProductLineFieldsState>();
                  _focusProduct = false;
                }),
                validator: (value) =>
                    value == null ? l10n.validationRequired : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _reason,
                decoration: InputDecoration(
                  labelText: l10n.fieldReasonOptional,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        LinesHeader(errorText: _itemsError ? l10n.itemsRequired : null),
        const SizedBox(height: AppSpacing.sm),
        if (fromId != null && destination != null)
          ProductLineFields(
            key: _fieldsKey,
            onAdd: _addLine,
            autofocusProduct: _focusProduct,
            alreadyAdded: (productId, batchId) =>
                quantityAlreadyAdded(_lines, productId, batchId),
            config: ProductLineConfig(
              needsVariant: true,
              // Las ubicaciones son las del almacén destino.
              locationWarehouseId: destination.id,
              locationRequired: true,
              batchMode: BatchMode.optional,
              batchWarehouseId: fromId,
              batchAvailableForExit: true,
              stockLimit: StockLimit.dispatchable,
            ),
          )
        else
          Text(l10n.transferChooseDestination),
        const SizedBox(height: AppSpacing.sm),
        for (final (index, line) in _lines.indexed)
          LineDraftCard(
            title: line.product.name,
            subtitle: line.summary(),
            onRemove: () =>
                setState(() => _lines = [..._lines]..removeAt(index)),
          ),
      ],
    );
  }
}
