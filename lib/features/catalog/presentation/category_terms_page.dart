import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/confirm_dialog.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_providers.dart';
import 'package:sga_bojanini/features/catalog/application/supplier_admin.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/features/catalog/presentation/terms_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Asignar (o quitar, con [removing]) de un proveedor todas las variantes de
/// una categoría.
class CategoryTermsPage extends ConsumerWidget {
  const CategoryTermsPage({
    required this.supplierId,
    super.key,
    this.removing = false,
  });

  final int supplierId;
  final bool removing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categorySearchProvider(''));
    return FormPage(
      title: removing
          ? l10n.supplierRemoveCategory
          : l10n.supplierAssignCategory,
      sources: [categories],
      onRetry: () => ref.invalidate(categorySearchProvider),
      builder: (_) => _CategoryForm(
        supplierId: supplierId,
        removing: removing,
        categories: categories.requireValue,
      ),
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({
    required this.supplierId,
    required this.removing,
    required this.categories,
  });

  final int supplierId;
  final bool removing;
  final List<ProductCategory> categories;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  final _terms = TermsControllers();
  int? _categoryId;

  @override
  void dispose() {
    _terms.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(supplierActionsProvider.notifier);
    final categoryId = _categoryId!;
    final String? done;
    if (widget.removing) {
      final confirmed = await ConfirmDialog.show(
        context,
        title: l10n.supplierRemoveCategory,
        message: l10n.supplierRemoveCategoryConfirm,
        confirmLabel: l10n.supplierRemoveCategory,
        destructive: true,
      );
      if (!confirmed) return;
      final removed = await actions.removeCategory(
        widget.supplierId,
        categoryId,
      );
      done = removed == null ? null : l10n.supplierCategoryRemoved(removed);
    } else {
      final result = await actions.assignCategory(
        widget.supplierId,
        categoryId,
        _terms.draft(),
      );
      done = result == null
          ? null
          : l10n.supplierCategoryAssigned(result.assigned, result.skipped);
    }
    if (done == null || !mounted) return;
    AppSnackbar.show(context, done);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WriteForm(
      submission: ref.watch(supplierActionsProvider),
      submitLabel: widget.removing
          ? l10n.supplierRemoveCategory
          : l10n.supplierAssignCategory,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _submit,
      children: [
        OptionDropdown<int>(
          label: l10n.productCategory,
          options: {
            for (final category in widget.categories)
              category.id: category.name,
          },
          value: _categoryId,
          onChanged: (value) => setState(() => _categoryId = value),
          validator: (value) => value == null ? l10n.validationRequired : null,
        ),
        if (!widget.removing) ...[
          Text(l10n.supplierCategoryHelp),
          TermsFields(controllers: _terms),
        ],
      ],
    );
  }
}
