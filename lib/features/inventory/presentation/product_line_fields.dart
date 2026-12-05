import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/warehouse/location_options.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/inventory/application/available_quantity.dart';
import 'package:sga_bojanini/features/inventory/application/lookup_providers.dart';
import 'package:sga_bojanini/features/inventory/data/batch.dart';
import 'package:sga_bojanini/features/inventory/presentation/batch_availability.dart';
import 'package:sga_bojanini/features/inventory/presentation/product_search_field.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

enum BatchMode { none, optional, required }

enum QuantityMode { none, positive, nonZero }

/// Margen para comparar cantidades decimales sin errores de redondeo.
const _quantityTolerance = 1e-9;

/// Qué campos pide una línea de producto según el tipo de movimiento.
class ProductLineConfig {
  const ProductLineConfig({
    this.needsVariant = false,
    this.locationWarehouseId,
    this.locationRequired = false,
    this.locationLabelOverride,
    this.batchMode = BatchMode.none,
    this.batchWarehouseId,
    this.batchAvailableForExit = false,
    this.quantityMode = QuantityMode.positive,
    this.stockLimit = StockLimit.none,
  });

  final bool needsVariant;

  /// Almacén del que salen las ubicaciones; `null` = sin campo de ubicación.
  final int? locationWarehouseId;
  final bool locationRequired;
  final String? locationLabelOverride;
  final BatchMode batchMode;
  final int? batchWarehouseId;
  final bool batchAvailableForExit;
  final QuantityMode quantityMode;

  /// Impide pedir más que el stock disponible (requiere [batchMode] activo).
  /// Con cantidad con signo, solo limita las cantidades negativas.
  final StockLimit stockLimit;
}

/// Valores capturados de una línea.
class ProductLineValue {
  const ProductLineValue({
    required this.product,
    this.variantId,
    this.locationId,
    this.batchId,
    this.quantity,
    this.batchLabel,
  });

  final GenericProduct product;
  final int? variantId;
  final int? locationId;
  final int? batchId;
  final double? quantity;
  final String? batchLabel;

  /// Misma línea (producto, variante, lote y ubicación): se unifican.
  bool sameLineAs(ProductLineValue other) =>
      product.id == other.product.id &&
      variantId == other.variantId &&
      batchId == other.batchId &&
      locationId == other.locationId;

  ProductLineValue withQuantity(double newQuantity) => ProductLineValue(
    product: product,
    variantId: variantId,
    locationId: locationId,
    batchId: batchId,
    quantity: newQuantity,
    batchLabel: batchLabel,
  );

  /// Resumen para la lista de líneas ya agregadas.
  String summary() {
    final parts = [
      if (quantity != null) AppFormat.decimal(quantity!, maxDecimals: 3),
      ?batchLabel,
    ];
    return parts.join(' · ');
  }
}

/// Campos de una línea de producto (producto, variante, ubicación, lote y
/// cantidad). Se usa dentro de una hoja o directamente en una pantalla.
class ProductLineFields extends ConsumerStatefulWidget {
  const ProductLineFields({
    required this.config,
    this.alreadyAdded,
    this.onAdd,
    this.autofocusProduct = false,
    super.key,
  });

  final ProductLineConfig config;

  /// Si se indica, con un producto elegido se ofrece el botón «Agregar» que
  /// la llama (listas de varias líneas); sin él los campos se validan desde
  /// fuera con [ProductLineFieldsState.validate].
  final VoidCallback? onAdd;

  /// El campo de producto toma el foco al mostrarse.
  final bool autofocusProduct;

  /// Cantidad que la lista ya tiene del producto en un lote (para validar el
  /// acumulado contra el stock); sin lista, cero.
  final double Function(int productId, int? batchId)? alreadyAdded;

  @override
  ConsumerState<ProductLineFields> createState() => ProductLineFieldsState();
}

class ProductLineFieldsState extends ConsumerState<ProductLineFields> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  GenericProduct? _product;
  int? _variantId;
  LocationOption? _location;
  Batch? _batch;
  bool _productError = false;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  /// Valida el formulario; devuelve los valores o `null` si hay errores.
  ProductLineValue? validate() {
    final product = _product;
    setState(() => _productError = product == null);
    if (!(_formKey.currentState?.validate() ?? false) || product == null) {
      return null;
    }
    final text = _quantity.text.trim().replaceAll(',', '.');
    return ProductLineValue(
      product: product,
      variantId: _variantId,
      locationId: _location?.id,
      batchId: _batch?.id,
      batchLabel: _batch?.lotNumber,
      quantity: widget.config.quantityMode == QuantityMode.none
          ? null
          : double.tryParse(text),
    );
  }

  void _applyProduct(GenericProduct product) {
    _product = product;
    _productError = false;
    _variantId = product.variants.length == 1
        ? product.variants.single.id
        : null;
    _batch = null;
  }

  void _onProductPicked(GenericProduct product) =>
      setState(() => _applyProduct(product));

  void _onProductCleared() => setState(() {
    _product = null;
    _variantId = null;
    _batch = null;
    _quantity.clear();
  });

  static String _batchLabel(Batch batch) {
    final quantity = AppFormat.decimal(
      batch.quantityAvailable ?? 0,
      maxDecimals: 3,
    );
    return '${batch.lotNumber} · $quantity';
  }

  String? _quantityValidator(AppLocalizations l10n, String? value) {
    final number = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (number == null) return l10n.validationNumber;
    return switch (widget.config.quantityMode) {
      QuantityMode.positive when number <= 0 => l10n.validationPositive,
      QuantityMode.nonZero when number == 0 => l10n.validationNonZero,
      _ => _stockValidator(l10n, number),
    };
  }

  ProductBatchQuery _batchQuery(GenericProduct product) => ProductBatchQuery(
    genericProductId: product.id,
    warehouseId: widget.config.batchWarehouseId,
    availableForExit: widget.config.batchAvailableForExit,
  );

  /// Solo en despachos: un kit se despacha según los kits que se pueden armar.
  bool _usesKitAvailability(GenericProduct product) =>
      widget.config.stockLimit == StockLimit.dispatchable &&
      product.productType == ProductType.kit;

  /// Saldo disponible ya cargado; `null` si aún no se pudo consultar. Con
  /// [net] descuenta lo que la lista ya pidió.
  double? _availableStock(GenericProduct product, {required bool net}) {
    double added(int? batchId) =>
        net ? widget.alreadyAdded?.call(product.id, batchId) ?? 0 : 0;
    if (_usesKitAvailability(product)) {
      final kits = ref.read(kitAvailabilityProvider(product.id)).value;
      return kits == null ? null : math.max(kits - added(null), 0);
    }
    final batches = ref
        .read(productBatchesProvider(_batchQuery(product)))
        .value;
    if (batches == null) return null;
    return availableQuantity(
      batches,
      widget.config.stockLimit,
      selected: _batch,
      locationId: _location?.id,
      variantId: _variantId,
      added: net ? added : null,
    );
  }

  String? _stockValidator(AppLocalizations l10n, double number) {
    final config = widget.config;
    final product = _product;
    if (config.stockLimit == StockLimit.none || product == null) return null;
    final outflow = config.quantityMode == QuantityMode.nonZero
        ? -number
        : number;
    if (outflow <= 0) return null;
    final total = _availableStock(product, net: false);
    final free = _availableStock(product, net: true);
    if (total == null || free == null) return l10n.validationStockUnknown;
    if (outflow - free <= _quantityTolerance) return null;
    String format(double value) => AppFormat.decimal(value, maxDecimals: 3);
    final added = total - free;
    return added > _quantityTolerance
        ? l10n.validationExceedsStockAdded(format(added), format(free))
        : l10n.validationExceedsStock(format(total));
  }

  /// Como [validate], pero un despacho sin lote elegido se reparte entre los
  /// lotes que saldrán (primero en vencer): cada línea trae su lote.
  List<ProductLineValue>? validateLines() {
    final value = validate();
    if (value == null) return null;
    final product = value.product;
    final config = widget.config;
    if (config.stockLimit != StockLimit.dispatchable ||
        value.batchId != null ||
        _usesKitAvailability(product)) {
      return [value];
    }
    final batches =
        ref.read(productBatchesProvider(_batchQuery(product))).value ?? [];
    final allocations = allocateFefo(
      batches,
      value.quantity!,
      variantId: _variantId,
      added: (batchId) => widget.alreadyAdded?.call(product.id, batchId) ?? 0,
    );
    return allocations
        ?.map(
          (allocation) => ProductLineValue(
            product: product,
            variantId: value.variantId,
            locationId: value.locationId,
            batchId: allocation.batch.id,
            batchLabel: allocation.batch.lotNumber,
            quantity: allocation.quantity,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = widget.config;
    final product = _product;
    final warehouseId = config.locationWarehouseId;
    if (product != null && _usesKitAvailability(product)) {
      // Precarga el saldo del kit para validar la cantidad al agregar.
      ref.watch(kitAvailabilityProvider(product.id));
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProductSearchField(
            product: product,
            onPicked: _onProductPicked,
            onCleared: _onProductCleared,
            autofocus: widget.autofocusProduct,
            errorText: _productError ? l10n.validationRequired : null,
          ),
          if (product != null &&
              config.stockLimit != StockLimit.none &&
              !_usesKitAvailability(product))
            BatchAvailability(
              query: _batchQuery(product),
              limit: config.stockLimit,
              unit: product.baseUnit?.abbreviation,
            ),
          if (product != null && config.needsVariant) ...[
            const SizedBox(height: AppSpacing.md),
            if (product.variants.isEmpty)
              UnavailableOptionField<int>(
                label: l10n.fieldVariant,
                validator: (_) => l10n.validationRequired,
                child: Text(l10n.noVariants),
              )
            else
              OptionDropdown<int>(
                label: l10n.fieldVariant,
                options: {
                  for (final variant in product.variants)
                    variant.id: [
                      variant.labBrand,
                      variant.commercialPresentation,
                    ].whereType<String>().join(' · '),
                },
                value: _variantId,
                onChanged: (value) => setState(() => _variantId = value),
                validator: (value) =>
                    value == null ? l10n.validationRequired : null,
              ),
          ],
          if (product != null && warehouseId != null) ...[
            const SizedBox(height: AppSpacing.md),
            AsyncOptionDropdown<LocationOption>(
              label: config.locationRequired
                  ? l10n.fieldLocation
                  : l10n.fieldLocationOptional,
              options: ref.watch(locationOptionsProvider(warehouseId)),
              labelOf: (option) => option.label,
              value: _location,
              nullLabel: config.locationRequired ? null : l10n.selectOption,
              emptyMessage: l10n.noLocations,
              onRetry: () =>
                  ref.invalidate(locationOptionsProvider(warehouseId)),
              onChanged: (option) => setState(() => _location = option),
              validator: (option) => config.locationRequired && option == null
                  ? l10n.validationRequired
                  : null,
            ),
          ],
          if (product != null && config.batchMode != BatchMode.none) ...[
            const SizedBox(height: AppSpacing.md),
            AsyncOptionDropdown<Batch>(
              label: l10n.fieldBatch,
              options: ref.watch(productBatchesProvider(_batchQuery(product))),
              labelOf: _batchLabel,
              value: _batch,
              nullLabel: config.batchMode == BatchMode.optional
                  ? l10n.fieldBatchFefo
                  : null,
              emptyMessage: l10n.noBatchesAvailable,
              onRetry: () => ref.invalidate(productBatchesProvider),
              onChanged: (batch) => setState(() => _batch = batch),
              validator: (batch) =>
                  config.batchMode == BatchMode.required && batch == null
                  ? l10n.validationRequired
                  : null,
            ),
          ],
          if (product != null && config.quantityMode != QuantityMode.none) ...[
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _quantity,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: InputDecoration(
                labelText: config.quantityMode == QuantityMode.nonZero
                    ? l10n.fieldSignedQuantity
                    : l10n.fieldQuantity,
                suffixText: product.baseUnit?.abbreviation,
              ),
              validator: (value) => _quantityValidator(l10n, value),
            ),
          ],
          if (product != null && widget.onAdd != null) ...[
            const SizedBox(height: AppSpacing.md),
            BojaniButton(
              label: l10n.lineAdded,
              icon: Icons.add,
              kind: BojaniButtonKind.secondary,
              onPressed: widget.onAdd,
            ),
          ],
        ],
      ),
    );
  }
}
