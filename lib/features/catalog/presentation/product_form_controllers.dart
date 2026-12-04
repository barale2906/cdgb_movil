import 'package:flutter/widgets.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

typedef FieldSpec = ({
  String label,
  TextEditingController controller,
  TextValidator validator,
});

/// Los campos de texto del formulario de producto y su paso a [ProductDraft].
class ProductFormControllers {
  ProductFormControllers(GenericProduct? product)
    : name = TextEditingController(text: product?.name),
      description = TextEditingController(text: product?.description),
      concentration = TextEditingController(text: product?.concentration),
      pharmaceuticalForm = TextEditingController(
        text: product?.pharmaceuticalForm,
      ),
      minStock = _number(product?.minStock),
      maxStock = _number(product?.maxStock),
      reorderPoint = _number(product?.reorderPoint),
      reorderQuantity = _number(product?.reorderQuantity),
      volume = _number(product?.volumeCm3),
      weight = _number(product?.weightKg);

  final TextEditingController name;
  final TextEditingController description;
  final TextEditingController concentration;
  final TextEditingController pharmaceuticalForm;
  final TextEditingController minStock;
  final TextEditingController maxStock;
  final TextEditingController reorderPoint;
  final TextEditingController reorderQuantity;
  final TextEditingController volume;
  final TextEditingController weight;

  static TextEditingController _number(double? value) =>
      TextEditingController(text: AppFormat.plain(value));

  /// Cantidades enteras en unidad base.
  List<FieldSpec> stockLevels(AppLocalizations l10n) {
    final count = optionalInteger(l10n, min: 0);
    return [
      (label: l10n.productMinStock, controller: minStock, validator: count),
      (
        label: l10n.productMaxStock,
        controller: maxStock,
        validator: (value) {
          // Cero significa «sin máximo».
          if ((int.tryParse(value?.trim() ?? '') ?? 0) == 0) {
            return count(value);
          }
          return optionalInteger(
            l10n,
            min: 0,
            atLeast: () => minStock.text,
          )(value);
        },
      ),
      (
        label: l10n.productReorderPoint,
        controller: reorderPoint,
        validator: count,
      ),
      (
        label: l10n.productReorderQuantity,
        controller: reorderQuantity,
        validator: count,
      ),
    ];
  }

  List<({String label, TextEditingController controller})> measures(
    AppLocalizations l10n,
  ) => [
    (label: l10n.productVolume, controller: volume),
    (label: l10n.productWeight, controller: weight),
  ];

  ProductDraft draft({
    required ProductType type,
    required int categoryId,
    required int baseUnitId,
    required int? classificationId,
    required bool requiresColdChain,
    required bool? isActive,
    required List<KitLine>? components,
  }) {
    int count(TextEditingController field) =>
        int.tryParse(field.text.trim()) ?? 0;
    return ProductDraft(
      type: type,
      name: name.text.trim(),
      categoryId: categoryId,
      baseUnitId: baseUnitId,
      classificationId: classificationId,
      description: blankToNull(description.text),
      concentration: blankToNull(concentration.text),
      pharmaceuticalForm: blankToNull(pharmaceuticalForm.text),
      volumeCm3: AppFormat.parseDecimal(volume.text),
      weightKg: AppFormat.parseDecimal(weight.text),
      requiresColdChain: requiresColdChain,
      minStock: count(minStock),
      maxStock: count(maxStock),
      reorderPoint: count(reorderPoint),
      reorderQuantity: count(reorderQuantity),
      isActive: isActive,
      components: components,
    );
  }

  void dispose() {
    for (final controller in [
      name,
      description,
      concentration,
      pharmaceuticalForm,
      minStock,
      maxStock,
      reorderPoint,
      reorderQuantity,
      volume,
      weight,
    ]) {
      controller.dispose();
    }
  }
}
