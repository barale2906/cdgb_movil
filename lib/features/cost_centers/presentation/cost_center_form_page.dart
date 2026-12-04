import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/cost_center.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_drafts.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [centerId]) o editar un centro de costo.
class CostCenterFormPage extends ConsumerWidget {
  const CostCenterFormPage({super.key, this.centerId});

  final int? centerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = centerId;
    // Sin proveedor derivado: al volver de otra pantalla se recargaría
    // mientras se construye.
    final current = id == null
        ? null
        : ref
              .watch(allCostCenterListProvider(''))
              .whenData(
                (all) => all.where((center) => center.id == id).firstOrNull,
              );
    return FormPage(
      title: id == null ? l10n.costCenterNew : l10n.costCenterEditTitle,
      sources: [?current],
      onRetry: () => ref.invalidate(allCostCenterListProvider),
      builder: (_) => _CenterForm(center: current?.value),
    );
  }
}

class _CenterForm extends ConsumerStatefulWidget {
  const _CenterForm({this.center});

  final CostCenter? center;

  @override
  ConsumerState<_CenterForm> createState() => _CenterFormState();
}

class _CenterFormState extends ConsumerState<_CenterForm> {
  late final _code = TextEditingController(text: widget.center?.code);
  late final _name = TextEditingController(text: widget.center?.name);
  late final _description = TextEditingController(
    text: widget.center?.description,
  );
  late bool _external = widget.center?.isExternal ?? false;
  late bool _active = widget.center?.isActive ?? true;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.center?.id;
    final draft = CostCenterDraft(
      code: _code.text.trim(),
      name: _name.text.trim(),
      isExternal: _external,
      description: blankToNull(_description.text),
      isActive: _active,
    );
    final saved = await ref
        .read(costCenterActionsProvider.notifier)
        .write((repository) => repository.saveCenter(draft, id: id));
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.costCenterCreated : l10n.costCenterUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(costCenterActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.center == null
          ? l10n.costCenterCreate
          : l10n.actionSave,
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
          controller: _code,
          maxLength: 20,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.fieldCode,
            errorText: submission.fieldError('code'),
          ),
          validator: requiredText(l10n),
        ),
        OptionDropdown<bool>(
          label: l10n.costCenterType,
          options: {
            false: l10n.costCenterInternal,
            true: l10n.costCenterExternal,
          },
          value: _external,
          onChanged: (value) => setState(() => _external = value ?? _external),
        ),
        LabeledTextField(
          label: l10n.fieldDescription,
          controller: _description,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.costCenterActive),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}
