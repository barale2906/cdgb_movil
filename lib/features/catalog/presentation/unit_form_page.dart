import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_actions.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_providers.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [unitId]) o editar una unidad de medida.
class UnitFormPage extends ConsumerWidget {
  const UnitFormPage({super.key, this.unitId});

  final int? unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = unitId;
    final current = id == null ? null : ref.watch(unitByIdProvider(id));
    return FormPage(
      title: id == null ? l10n.unitNew : l10n.unitEditTitle,
      sources: [?current],
      onRetry: () => ref.invalidate(unitByIdProvider),
      builder: (_) => _UnitForm(unit: current?.value),
    );
  }
}

class _UnitForm extends ConsumerStatefulWidget {
  const _UnitForm({this.unit});

  final UnitOfMeasure? unit;

  @override
  ConsumerState<_UnitForm> createState() => _UnitFormState();
}

class _UnitFormState extends ConsumerState<_UnitForm> {
  late final _name = TextEditingController(text: widget.unit?.name);
  late final _abbreviation = TextEditingController(
    text: widget.unit?.abbreviation,
  );
  late bool _base = widget.unit?.isBase ?? false;
  late bool _active = widget.unit?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    _abbreviation.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.unit?.id;
    final saved = await ref
        .read(catalogSettingsActionsProvider.notifier)
        .save(
          UnitDraft(
            name: _name.text.trim(),
            abbreviation: _abbreviation.text.trim(),
            isBase: _base,
            isActive: id == null ? null : _active,
          ),
          id: id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.unitCreated : l10n.unitUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(catalogSettingsActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.unit == null ? l10n.unitCreate : l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        TextFormField(
          controller: _name,
          maxLength: 100,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.fieldName,
            errorText: submission.fieldError('name'),
          ),
          validator: requiredText(l10n),
        ),
        TextFormField(
          controller: _abbreviation,
          maxLength: 10,
          decoration: InputDecoration(
            labelText: l10n.unitAbbreviation,
            errorText: submission.fieldError('abbreviation'),
          ),
          validator: requiredText(l10n),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.unitIsBase),
          value: _base,
          onChanged: (value) => setState(() => _base = value),
        ),
        if (widget.unit != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.unitActive),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
      ],
    );
  }
}
