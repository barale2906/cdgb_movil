import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sga_bojanini/core/purchasing/purchase_order.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/features/inventory/data/movement_requests.dart';
import 'package:sga_bojanini/features/inventory/presentation/entry_line_fields.dart';
import 'package:sga_bojanini/features/inventory/presentation/lot_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Captura de lo recibido de una línea de la orden: el producto y la
/// presentación vienen fijos; se piden cantidad y datos del lote.
class OrderLineFields extends StatefulWidget {
  const OrderLineFields({
    required this.item,
    required this.pending,
    required this.warehouseId,
    required this.onAdded,
    super.key,
  });

  final PurchaseOrderItem item;

  /// Presentaciones que aún se pueden recibir en esta entrada.
  final int pending;
  final int warehouseId;
  final ValueChanged<EntryDraft> onAdded;

  @override
  State<OrderLineFields> createState() => _OrderLineFieldsState();
}

class _OrderLineFieldsState extends State<OrderLineFields> {
  final _formKey = GlobalKey<FormState>();
  final _lot = LotDetails();
  late final _quantity = TextEditingController(text: '${widget.pending}');

  @override
  void dispose() {
    _lot.dispose();
    _quantity.dispose();
    super.dispose();
  }

  String? _validateQuantity(String? value) {
    final l10n = AppLocalizations.of(context);
    final quantity = int.tryParse((value ?? '').trim());
    if (quantity == null || quantity <= 0) return l10n.validationPositive;
    return quantity > widget.pending ? l10n.orderQuantityExceedsPending : null;
  }

  void _add() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final item = widget.item;
    final quantity = int.parse(_quantity.text.trim());
    widget.onAdded(
      EntryDraft(
        EntryItem(
          productVariantId: item.productVariantId!,
          locationId: _lot.location!.id,
          lotNumber: _lot.number.text.trim(),
          expirationDate: _lot.expiration!,
          manufacturingDate: _lot.manufacturing,
          presentationId: item.productPresentationId,
          quantityInPresentation: quantity.toDouble(),
          notes: _lot.trimmedNotes,
        ),
        item.productName ?? AppLocalizations.of(context).notAvailable,
        orderItemId: item.id,
        orderQuantity: quantity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _quantity,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.fieldQuantityReceived,
              suffixText: widget.item.presentation?.name,
            ),
            validator: _validateQuantity,
          ),
          const SizedBox(height: AppSpacing.md),
          LotFields(
            details: _lot,
            warehouseId: widget.warehouseId,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _lot.notes,
            decoration: InputDecoration(labelText: l10n.fieldNotes),
          ),
          const SizedBox(height: AppSpacing.md),
          BojaniButton(
            label: l10n.lineAdded,
            icon: Icons.add,
            kind: BojaniButtonKind.secondary,
            onPressed: _add,
          ),
        ],
      ),
    );
  }
}
