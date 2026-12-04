import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';
import 'package:sga_bojanini/features/catalog/presentation/kit_lines_field.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_form_controllers.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

class ProductForm extends ConsumerStatefulWidget {
  const ProductForm({
    required this.categories,
    required this.units,
    required this.classifications,
    super.key,
    this.product,
  });

  final GenericProduct? product;
  final List<ProductCategory> categories;
  final List<UnitOfMeasure> units;
  final List<ProductClassification> classifications;

  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  late final _fields = ProductFormControllers(widget.product);
  late ProductType _type = widget.product?.productType ?? ProductType.simple;
  late int? _categoryId = widget.product?.category?.id;
  late int? _unitId = widget.product?.baseUnit?.id;
  late int? _classificationId = widget.product?.classification?.id;
  late bool _coldChain = widget.product?.requiresColdChain ?? false;
  late bool _active = widget.product?.isActive ?? true;
  List<KitLine> _lines = const [];

  bool get _isNew => widget.product == null;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  ProductClassification? get _classification => widget.classifications
      .where((c) => c.id == _classificationId)
      .firstOrNull;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.product?.id;
    final saved = await ref
        .read(productActionsProvider.notifier)
        .saveProduct(
          _fields.draft(
            type: _type,
            categoryId: _categoryId!,
            baseUnitId: _unitId!,
            classificationId: _classificationId,
            requiresColdChain: _coldChain,
            isActive: _isNew ? null : _active,
            components: _isNew && _type == ProductType.kit ? _lines : null,
          ),
          id: id,
        );
    if (saved == null || !mounted) return;
    AppSnackbar.show(
      context,
      _isNew ? l10n.productCreated : l10n.productUpdated,
    );
    if (_isNew) {
      context.pushReplacement(ProductPaths.detail(saved));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(productActionsProvider);
    final classification = _classification;
    bool asks(ClassificationFlag flag) =>
        classification?.flags.contains(flag) ?? false;

    return WriteForm(
      submission: submission,
      submitLabel: _isNew ? l10n.productCreate : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        if (_isNew)
          SegmentedButton<ProductType>(
            segments: [
              ButtonSegment(
                value: ProductType.simple,
                label: Text(l10n.productTypeSimple),
              ),
              ButtonSegment(
                value: ProductType.kit,
                label: Text(l10n.productTypeKit),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (value) => setState(() => _type = value.single),
          ),
        TextFormField(
          controller: _fields.name,
          maxLength: 255,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        OptionDropdown<int>(
          label: l10n.productCategory,
          options: {
            // El valor actual se conserva aunque ya no venga en la lista.
            if (widget.product?.category case final current?)
              current.id: current.name,
            for (final category in widget.categories)
              if (category.isActive || category.id == _categoryId)
                category.id: category.name,
          },
          value: _categoryId,
          onChanged: (value) => setState(() => _categoryId = value),
          validator: (value) => value == null ? l10n.validationRequired : null,
        ),
        OptionDropdown<int>(
          label: l10n.productBaseUnit,
          options: {
            if (widget.product?.baseUnit case final current?)
              current.id: current.name,
            for (final unit in widget.units)
              if (unit.isActive || unit.id == _unitId)
                unit.id: '${unit.name} (${unit.abbreviation})',
          },
          value: _unitId,
          onChanged: (value) => setState(() => _unitId = value),
          validator: (value) => value == null ? l10n.validationRequired : null,
        ),
        OptionDropdown<int>(
          label: l10n.productClassification,
          nullLabel: l10n.productNoClassification,
          options: {
            if (widget.product?.classification case final current?)
              current.id: current.name,
            for (final item in widget.classifications) item.id: item.name,
          },
          value: _classificationId,
          onChanged: (value) => setState(() => _classificationId = value),
        ),
        LabeledTextField(
          label: l10n.fieldDescription,
          controller: _fields.description,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
        if (asks(ClassificationFlag.concentration))
          LabeledTextField(
            label: l10n.productConcentration,
            controller: _fields.concentration,
            maxLength: 100,
          ),
        if (asks(ClassificationFlag.pharmaFields))
          LabeledTextField(
            label: l10n.productPharmaceuticalForm,
            controller: _fields.pharmaceuticalForm,
            maxLength: 150,
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.productRequiresColdChain),
          value: _coldChain,
          onChanged: (value) => setState(() => _coldChain = value),
        ),
        Text(
          l10n.productStockLevels,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final field in _fields.stockLevels(l10n))
          LabeledTextField(
            label: field.label,
            controller: field.controller,
            keyboardType: TextInputType.number,
            validator: field.validator,
          ),
        for (final field in _fields.measures(l10n))
          LabeledTextField(
            label: field.label,
            controller: field.controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: optionalNumber(l10n, min: 0),
          ),
        if (_isNew && _type == ProductType.kit)
          KitLinesField(
            lines: _lines,
            onChanged: (lines) => setState(() => _lines = lines),
          ),
        if (!_isNew)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.productActive),
            subtitle: Text(l10n.productActiveHelp),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
      ],
    );
  }
}
