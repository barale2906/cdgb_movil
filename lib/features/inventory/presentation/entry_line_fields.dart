import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_presentation.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/inventory/data/movement_requests.dart';
import 'package:sga_bojanini/features/inventory/presentation/lot_fields.dart';
import 'package:sga_bojanini/features/inventory/presentation/product_search_field.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

class EntryDraft {
  const EntryDraft(
    this.item,
    this.productName, {
    this.orderItemId,
    this.orderQuantity,
  });

  final EntryItem item;
  final String productName;

  /// Línea de la orden de compra que se recibe y cuántas presentaciones;
  /// `null` si el producto no viene de una orden.
  final int? orderItemId;
  final int? orderQuantity;

  String get summary {
    final quantity = item.quantityBase ?? item.quantityInPresentation ?? 0;
    final expiration = AppFormat.date(item.expirationDate.toIso8601String());
    return '${AppFormat.decimal(quantity, maxDecimals: 3)} · '
        '${item.lotNumber} · $expiration';
  }
}

/// Captura de una línea de entrada dentro del formulario: busca el producto y,
/// al elegirlo, pide ubicación, lote, vencimiento y cantidad. Se reinicia
/// (cambiando su `key`) después de cada [onAdded].
class EntryLineFields extends ConsumerStatefulWidget {
  const EntryLineFields({
    required this.warehouseId,
    required this.onAdded,
    super.key,
    this.autofocusProduct = false,
  });

  final int warehouseId;
  final ValueChanged<EntryDraft> onAdded;

  /// El campo de producto toma el foco al mostrarse.
  final bool autofocusProduct;

  @override
  ConsumerState<EntryLineFields> createState() => _EntryLineFieldsState();
}

class _EntryLineFieldsState extends ConsumerState<EntryLineFields> {
  final _formKey = GlobalKey<FormState>();
  final _lot = LotDetails();
  final _quantity = TextEditingController();
  GenericProduct? _product;
  int? _variantId;
  ProductPresentation? _presentation;
  bool _productError = false;

  @override
  void dispose() {
    _lot.dispose();
    _quantity.dispose();
    super.dispose();
  }

  void _pickProduct(GenericProduct product) => setState(() {
    _product = product;
    _productError = false;
    _variantId = product.variants.length == 1
        ? product.variants.single.id
        : null;
    _presentation = null;
  });

  void _clearProduct() => setState(() {
    _product = null;
    _variantId = null;
    _presentation = null;
  });

  void _add() {
    final product = _product;
    setState(() => _productError = product == null);
    if (!(_formKey.currentState?.validate() ?? false) || product == null) {
      return;
    }
    final quantity = double.parse(_quantity.text.trim().replaceAll(',', '.'));
    final presentation = _presentation;
    widget.onAdded(
      EntryDraft(
        EntryItem(
          productVariantId: _variantId!,
          locationId: _lot.location!.id,
          lotNumber: _lot.number.text.trim(),
          expirationDate: _lot.expiration!,
          manufacturingDate: _lot.manufacturing,
          quantityBase: presentation == null ? quantity : null,
          presentationId: presentation?.id,
          quantityInPresentation: presentation == null ? null : quantity,
          notes: _lot.trimmedNotes,
        ),
        product.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final product = _product;
    final presentations = product == null
        ? null
        : ref.watch(presentationsProvider(product.id));

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProductSearchField(
            product: product,
            onPicked: _pickProduct,
            onCleared: _clearProduct,
            autofocus: widget.autofocusProduct,
            errorText: _productError ? l10n.validationRequired : null,
          ),
          if (product != null) ...[
            const SizedBox(height: AppSpacing.md),
            OptionDropdown<int>(
              label: l10n.fieldVariant,
              options: {
                for (final v in product.variants)
                  v.id: [
                    v.labBrand,
                    v.commercialPresentation,
                  ].whereType<String>().join(' · '),
              },
              value: _variantId,
              onChanged: (value) => setState(() => _variantId = value),
              validator: (value) =>
                  value == null ? l10n.validationRequired : null,
            ),
            const SizedBox(height: AppSpacing.md),
            LotFields(
              details: _lot,
              warehouseId: widget.warehouseId,
              onChanged: () => setState(() {}),
            ),
            if (presentations != null) ...[
              const SizedBox(height: AppSpacing.md),
              AsyncOptionDropdown<ProductPresentation>(
                label: l10n.fieldPresentation,
                options: presentations,
                labelOf: (p) => p.name,
                value: _presentation,
                nullLabel: l10n.fieldBaseUnitDirect,
                onRetry: () => ref.invalidate(presentationsProvider),
                onChanged: (value) => setState(() => _presentation = value),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _quantity,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.fieldQuantity,
                suffixText:
                    _presentation?.name ?? product.baseUnit?.abbreviation,
              ),
              validator: (value) {
                final number = double.tryParse(
                  (value ?? '').trim().replaceAll(',', '.'),
                );
                if (number == null) return l10n.validationNumber;
                return number <= 0 ? l10n.validationPositive : null;
              },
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
        ],
      ),
    );
  }
}
