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
import 'package:sga_bojanini/features/catalog/presentation/classification_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

const _codeLength = 20;

/// Crear (sin [classificationId]) o editar una clasificación de producto.
class ClassificationFormPage extends ConsumerWidget {
  const ClassificationFormPage({super.key, this.classificationId});

  final int? classificationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = classificationId;
    final current = id == null
        ? null
        : ref.watch(classificationByIdProvider(id));
    return FormPage(
      title: id == null ? l10n.classificationNew : l10n.classificationEditTitle,
      sources: [?current],
      onRetry: () => ref.invalidate(classificationByIdProvider),
      builder: (_) => _ClassificationForm(classification: current?.value),
    );
  }
}

class _ClassificationForm extends ConsumerStatefulWidget {
  const _ClassificationForm({this.classification});

  final ProductClassification? classification;

  @override
  ConsumerState<_ClassificationForm> createState() =>
      _ClassificationFormState();
}

class _ClassificationFormState extends ConsumerState<_ClassificationForm> {
  late final _name = TextEditingController(text: widget.classification?.name);
  late final _code = TextEditingController(text: widget.classification?.code);
  late final _description = TextEditingController(
    text: widget.classification?.description,
  );
  late final Set<ClassificationFlag> _flags = {
    ...?widget.classification?.flags,
  };

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final id = widget.classification?.id;
    final name = _name.text.trim();
    final saved = await ref
        .read(catalogSettingsActionsProvider.notifier)
        .save(
          ClassificationDraft(
            name: name,
            code:
                blankToNull(_code.text) ??
                codeFromName(name, maxLength: _codeLength),
            description: blankToNull(_description.text),
            flags: {..._flags},
          ),
          id: id,
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(
      context,
      id == null ? l10n.classificationCreated : l10n.classificationUpdated,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final submission = ref.watch(catalogSettingsActionsProvider);
    return WriteForm(
      submission: submission,
      submitLabel: widget.classification == null
          ? l10n.classificationCreate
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
          maxLength: _codeLength,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.fieldCode,
            helperText: l10n.codeFromNameHelp,
            helperMaxLines: 3,
            errorText: submission.fieldError('code'),
          ),
        ),
        TextFormField(
          controller: _description,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.fieldDescription),
        ),
        Text(
          l10n.classificationFields,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Column(
          children: [
            for (final flag in ClassificationFlag.values)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(classificationFlagLabel(l10n, flag)),
                value: _flags.contains(flag),
                onChanged: (on) => setState(
                  () => on ? _flags.add(flag) : _flags.remove(flag),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
