import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/assets/application/asset_catalog_admin.dart';
import 'package:sga_bojanini/features/assets/data/asset.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalog_drafts.dart';
import 'package:sga_bojanini/features/assets/data/asset_enums.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [categoryId]) o editar una categoría de activos.
class AssetCategoryFormPage extends ConsumerWidget {
  const AssetCategoryFormPage({super.key, this.categoryId});

  final int? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = categoryId;
    // Sin proveedor derivado: al volver de otra pantalla se recargaría
    // mientras se construye.
    final current = id == null
        ? null
        : ref
              .watch(allCategoryListProvider(''))
              .whenData((all) => all.where((c) => c.id == id).firstOrNull);
    return FormPage(
      title: id == null ? l10n.assetCategoryNew : l10n.assetCategoryEdit,
      sources: [?current],
      onRetry: () => ref.invalidate(allCategoryListProvider),
      builder: (_) => _CategoryForm(category: current?.value),
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({this.category});

  final AssetCategory? category;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  late final _name = TextEditingController(text: widget.category?.name);
  late final _code = TextEditingController(text: widget.category?.code);
  late final _description = TextEditingController(
    text: widget.category?.description,
  );
  late AssetType? _type = widget.category?.assetType;
  late bool _active = widget.category?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.category?.id;
    final draft = CategoryDraft(
      code: _code.text.trim(),
      name: _name.text.trim(),
      assetType: _type!,
      description: blankToNull(_description.text),
      isActive: _active,
    );
    final saved = await ref
        .read(assetCatalogActionsProvider.notifier)
        .write((repository) => repository.saveCategory(draft, id: id));
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.assetCategoryCreated : l10n.assetCategoryUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(assetCatalogActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.category == null
          ? l10n.assetCategoryCreate
          : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _name,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _code,
          maxLength: 20,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.fieldCode,
            errorText: submission.fieldError('code'),
          ),
          validator: requiredText(l10n),
        ),
        OptionDropdown<AssetType>(
          label: l10n.assetType,
          options: {
            for (final type in AssetType.values)
              if (type != AssetType.unknown) type: assetTypeLabel(l10n, type),
          },
          value: _type,
          onChanged: (value) => setState(() => _type = value),
          validator: (value) => value == null ? l10n.validationRequired : null,
        ),
        LabeledTextField(
          label: l10n.fieldDescription,
          controller: _description,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.assetCategoryActive),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}
