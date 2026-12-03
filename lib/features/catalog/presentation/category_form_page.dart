import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/code_from_name.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_actions.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_providers.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/features/catalog/presentation/category_tree.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [categoryId]) o editar una categoría.
class CategoryFormPage extends ConsumerWidget {
  const CategoryFormPage({super.key, this.categoryId});

  final int? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = categoryId;
    final all = ref.watch(categorySearchProvider(''));
    final current = id == null ? null : ref.watch(categoryByIdProvider(id));
    return FormPage(
      title: id == null ? l10n.categoryNew : l10n.categoryEditTitle,
      sources: [all, ?current],
      onRetry: () => ref
        ..invalidate(categorySearchProvider)
        ..invalidate(categoryByIdProvider),
      builder: (_) => _CategoryForm(
        category: current?.value,
        parents: possibleParents(all.requireValue, id),
      ),
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({required this.parents, this.category});

  final ProductCategory? category;
  final List<ProductCategory> parents;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  late final _name = TextEditingController(text: widget.category?.name);
  late final _code = TextEditingController(text: widget.category?.code);
  late final _description = TextEditingController(
    text: widget.category?.description,
  );
  late int? _parentId = widget.category?.parentId;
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
    final name = _name.text.trim();
    final saved = await ref
        .read(catalogSettingsActionsProvider.notifier)
        .save(
          CategoryDraft(
            name: name,
            code: blankToNull(_code.text) ?? codeFromName(name),
            parentId: _parentId,
            description: blankToNull(_description.text),
            isActive: id == null ? null : _active,
          ),
          id: id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.categoryCreated : l10n.categoryUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(catalogSettingsActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.category == null
          ? l10n.categoryCreate
          : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _name,
          maxLength: 255,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _code,
          maxLength: 50,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.fieldCode,
            helperText: l10n.codeFromNameHelp,
            helperMaxLines: 3,
            errorText: submission.fieldError('code'),
          ),
        ),
        DropdownButtonFormField<int?>(
          initialValue: _parentId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.categoryParent,
            errorText: submission.fieldError('parent_id'),
          ),
          items: [
            DropdownMenuItem(child: Text(l10n.categoryNoParent)),
            for (final parent in widget.parents)
              DropdownMenuItem(
                value: parent.id,
                child: Text(parent.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) => _parentId = value,
        ),
        TextFormField(
          controller: _description,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.fieldDescription),
        ),
        if (widget.category != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.categoryActive),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
      ],
    );
  }
}
