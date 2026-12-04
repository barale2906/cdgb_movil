import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/product_presentation.dart';
import 'package:sga_bojanini/core/utils/code_from_name.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_actions.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/catalog_settings.dart';
import 'package:sga_bojanini/features/catalog/presentation/presentation_tree.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

class PresentationForm extends ConsumerStatefulWidget {
  const PresentationForm({
    required this.all,
    required this.units,
    super.key,
    this.presentation,
  });

  final ProductPresentation? presentation;
  final List<ProductPresentation> all;
  final List<UnitOfMeasure> units;

  @override
  ConsumerState<PresentationForm> createState() => _PresentationFormState();
}

class _PresentationFormState extends ConsumerState<PresentationForm> {
  late final ProductPresentation? _current = widget.presentation;
  late final _name = TextEditingController(text: _current?.name);
  late final _code = TextEditingController(text: _current?.code);
  late final _quantity = TextEditingController(
    text: _current?.quantityPerParent?.toString(),
  );
  late final _factor = TextEditingController(
    text: AppFormat.plain(_current?.factorToBase),
  );
  late int? _unitId = _current?.unitsOfMeasureId;
  late int? _parentId = _current?.parentId;
  late bool _active = _current?.isActive ?? true;

  /// El servidor no deja cambiar la forma de una con dependientes.
  late final bool _locked =
      _current != null && widget.all.any((p) => p.parentId == _current.id);

  @override
  void dispose() {
    for (final controller in [_name, _code, _quantity, _factor]) {
      controller.dispose();
    }
    super.dispose();
  }

  ProductPresentation? get _parent =>
      widget.all.where((p) => p.id == _parentId).firstOrNull;

  int? get _resultingFactor {
    final parent = _parent;
    if (parent == null) return int.tryParse(_factor.text.trim());
    return childFactor(parent, int.tryParse(_quantity.text.trim()));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = _current?.id;
    final name = _name.text.trim();
    final parent = _parent;
    final saved = await ref
        .read(catalogSettingsActionsProvider.notifier)
        .save(
          PresentationDraft(
            name: name,
            code: blankToNull(_code.text) ?? codeFromName(name),
            unitId: _unitId!,
            parentId: parent?.id,
            quantityPerParent: parent == null
                ? null
                : int.parse(_quantity.text.trim()),
            factorToBase: _resultingFactor!,
            level: parent == null ? 1 : parent.level + 1,
            sortOrder: _current?.sortOrder ?? 0,
            isActive: id == null ? null : _active,
          ),
          id: id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.presentationCreated : l10n.presentationUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(catalogSettingsActionsProvider);
    final parent = _parent;
    final factor = _resultingFactor;
    return WriteForm(
      submission: submission,
      submitLabel: _current == null ? l10n.presentationCreate : l10n.actionSave,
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
        OptionDropdown<int>(
          label: l10n.presentationContainer,
          options: {
            for (final unit in widget.units)
              if (unit.isActive || unit.id == _unitId) unit.id: unit.name,
          },
          value: _unitId,
          onChanged: (value) => setState(() => _unitId = value),
          validator: (value) => value == null ? l10n.validationRequired : null,
        ),
        if (_locked)
          Text(l10n.presentationLocked)
        else ...[
          OptionDropdown<int>(
            label: l10n.presentationParent,
            nullLabel: l10n.presentationNoParent,
            options: {
              for (final item in possibleParentPresentations(
                widget.all,
                _current?.id,
              ))
                item.id: item.name,
            },
            value: _parentId,
            onChanged: (value) => setState(() => _parentId = value),
          ),
          if (parent == null)
            _CountField(
              label: l10n.presentationFactor,
              controller: _factor,
              onChanged: () => setState(() {}),
            )
          else
            _CountField(
              key: ValueKey(parent.id),
              label: l10n.presentationPerParent(parent.name),
              controller: _quantity,
              onChanged: () => setState(() {}),
              extra: (value) => childFactor(parent, value) == null
                  ? l10n.presentationNotDivisible(
                      AppFormat.decimal(parent.factorToBase ?? 0),
                    )
                  : null,
            ),
          if (parent != null && factor != null)
            Text(l10n.presentationFactorPreview(AppFormat.decimal(factor))),
        ],
        if (_current != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.presentationActive),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
      ],
    );
  }
}

/// Entero obligatorio mayor que cero.
class _CountField extends StatelessWidget {
  const _CountField({
    required this.label,
    required this.controller,
    required this.onChanged,
    super.key,
    this.extra,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  /// Regla adicional sobre el número ya válido.
  final String? Function(int value)? extra;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label, errorMaxLines: 3),
      validator: (value) =>
          requiredText(l10n)(value) ??
          optionalInteger(l10n, min: 1)(value) ??
          extra?.call(int.parse(value!.trim())),
      onChanged: (_) => onChanged(),
    );
  }
}
