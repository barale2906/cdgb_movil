import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [variantId]) o editar una variante (marca) de un producto.
class VariantFormPage extends ConsumerWidget {
  const VariantFormPage({required this.productId, super.key, this.variantId});

  final int productId;
  final int? variantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final product = ref.watch(productDetailProvider(productId));
    return FormPage(
      title: variantId == null ? l10n.variantNew : l10n.variantEditTitle,
      sources: [product],
      onRetry: () => ref.invalidate(productDetailProvider(productId)),
      builder: (_) => _VariantForm(
        productId: productId,
        variant: product.requireValue.variants
            .where((v) => v.id == variantId)
            .firstOrNull,
      ),
    );
  }
}

class _VariantForm extends ConsumerStatefulWidget {
  const _VariantForm({required this.productId, this.variant});

  final int productId;
  final ProductVariant? variant;

  @override
  ConsumerState<_VariantForm> createState() => _VariantFormState();
}

class _VariantFormState extends ConsumerState<_VariantForm> {
  late final _brand = TextEditingController(text: widget.variant?.labBrand);
  late final _sku = TextEditingController(text: widget.variant?.brandSku);
  late final _risk = TextEditingController(text: widget.variant?.riskLevel);
  late final _presentation = TextEditingController(
    text: widget.variant?.commercialPresentation,
  );
  late final _serie = TextEditingController(
    text: widget.variant?.serieReference,
  );
  late final _life = TextEditingController(text: widget.variant?.usefulLife);
  late bool _active = widget.variant?.isActive ?? true;

  @override
  void dispose() {
    for (final controller in [
      _brand,
      _sku,
      _risk,
      _presentation,
      _serie,
      _life,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.variant?.id;
    final saved = await ref
        .read(productActionsProvider.notifier)
        .saveVariant(
          widget.productId,
          VariantDraft(
            labBrand: _brand.text.trim(),
            brandSku: blankToNull(_sku.text),
            riskLevel: blankToNull(_risk.text),
            commercialPresentation: blankToNull(_presentation.text),
            serieReference: blankToNull(_serie.text),
            usefulLife: blankToNull(_life.text),
            isActive: id == null ? null : _active,
          ),
          id: id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.variantCreated : l10n.variantUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(productActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.variant == null
          ? l10n.variantCreate
          : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _brand,
          maxLength: 255,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.variantBrand,
            errorText: submission.fieldError('lab_brand'),
          ),
          validator: requiredText(l10n),
        ),
        LabeledTextField(
          label: l10n.variantSku,
          controller: _sku,
          maxLength: 100,
        ),
        LabeledTextField(
          label: l10n.variantRisk,
          controller: _risk,
          maxLength: 100,
        ),
        LabeledTextField(
          label: l10n.variantPresentation,
          controller: _presentation,
          maxLength: 150,
        ),
        LabeledTextField(
          label: l10n.variantSerie,
          controller: _serie,
          maxLength: 150,
        ),
        LabeledTextField(
          label: l10n.variantUsefulLife,
          controller: _life,
          maxLength: 100,
        ),
        if (widget.variant != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.variantActive),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
      ],
    );
  }
}
