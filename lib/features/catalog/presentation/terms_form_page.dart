import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/supplier_admin.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_variant.dart';
import 'package:sga_bojanini/features/catalog/presentation/terms_fields.dart';
import 'package:sga_bojanini/features/catalog/presentation/terms_product_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Asignar una variante a un proveedor (sin [variantId]) o cambiar sus
/// condiciones.
class TermsFormPage extends ConsumerWidget {
  const TermsFormPage({required this.supplierId, super.key, this.variantId});

  final int supplierId;
  final int? variantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final assigned = ref.watch(supplierVariantsProvider(supplierId));
    return FormPage(
      title: variantId == null
          ? l10n.supplierAssignProduct
          : l10n.termsEditTitle,
      sources: [assigned],
      onRetry: () => ref.invalidate(supplierVariantsProvider(supplierId)),
      builder: (_) => _TermsForm(
        supplierId: supplierId,
        current: assigned.requireValue
            .where((v) => v.id == variantId)
            .firstOrNull,
        taken: {for (final item in assigned.requireValue) item.id},
      ),
    );
  }
}

class _TermsForm extends ConsumerStatefulWidget {
  const _TermsForm({
    required this.supplierId,
    required this.taken,
    this.current,
  });

  final int supplierId;
  final SupplierVariant? current;

  /// Variantes que el proveedor ya tiene.
  final Set<int> taken;

  @override
  ConsumerState<_TermsForm> createState() => _TermsFormState();
}

class _TermsFormState extends ConsumerState<_TermsForm> {
  late final _terms = TermsControllers(widget.current?.pivot);
  late int? _productId = widget.current?.generic?.id;
  late int? _variantId = widget.current?.id;
  late int? _presentationId = widget.current?.pivot.productPresentationId;

  @override
  void dispose() {
    _terms.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(supplierActionsProvider.notifier);
    final draft = _terms.draft(presentationId: _presentationId);
    final saved = widget.current == null
        ? await actions.assign(widget.supplierId, _variantId!, draft)
        : await actions.updateTerms(widget.supplierId, _variantId!, draft);
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.termsSaved);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WriteForm(
      submission: ref.watch(supplierActionsProvider),
      submitLabel: widget.current == null
          ? l10n.supplierAssignProduct
          : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        if (widget.current case final current?)
          Text(
            [?current.generic?.name, ?current.labBrand].join(' · '),
            style: Theme.of(context).textTheme.titleSmall,
          )
        else
          ProductVariantFields(
            productId: _productId,
            variantId: _variantId,
            taken: widget.taken,
            onProduct: (id) => setState(() {
              _productId = id;
              _variantId = null;
              _presentationId = null;
            }),
            onVariant: (id) => setState(() => _variantId = id),
          ),
        if (_productId case final productId?)
          PresentationChoice(
            productId: productId,
            value: _presentationId,
            onChanged: (id) => setState(() => _presentationId = id),
          ),
        TextFormField(
          controller: _terms.sku,
          maxLength: 100,
          decoration: InputDecoration(labelText: l10n.termsSku),
        ),
        TermsFields(controllers: _terms),
      ],
    );
  }
}
