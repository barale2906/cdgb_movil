import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/clinical/procedure_match.dart';
import 'package:sga_bojanini/core/clinical/procedure_record.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/clinical/application/record_actions.dart';
import 'package:sga_bojanini/features/clinical/data/record_changes.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Campos de la edición de un registro. Mismos datos que el formulario del
/// web; cambiar el procedimiento no altera el valor ya guardado.
class RecordEditForm extends ConsumerStatefulWidget {
  const RecordEditForm({
    required this.record,
    required this.today,
    required this.pickerPath,
    super.key,
  });

  final ProcedureRecord record;

  /// Hoy en Colombia: la atención no puede ser futura.
  final DateTime today;

  /// Ruta del selector de procedimiento.
  final String pickerPath;

  @override
  ConsumerState<RecordEditForm> createState() => _RecordEditFormState();
}

class _RecordEditFormState extends ConsumerState<RecordEditForm> {
  late final ProcedureRecord _record = widget.record;
  late final _externalId = TextEditingController(
    text: _record.patientExternalId,
  );
  late final _document = TextEditingController(text: _record.patientDocument);
  late final _firstName = TextEditingController(text: _record.patientFirstName);
  late final _lastName = TextEditingController(text: _record.patientLastName);
  late final _quantity = TextEditingController(
    text: AppFormat.plain(_record.quantity),
  );
  late final _unitPrice = TextEditingController(
    text: AppFormat.plain(_record.unitPrice),
  );
  final _notes = TextEditingController();
  late int? _serviceId = _record.medicalServiceId;
  late String? _serviceName = _record.medicalServiceName;
  late DateTime? _date = DateTime.tryParse(_record.serviceDate ?? '');
  late bool _active = _record.isActive;

  List<TextEditingController> get _controllers => [
    _externalId,
    _document,
    _firstName,
    _lastName,
    _quantity,
    _unitPrice,
    _notes,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickService() async {
    final picked = await context.push<ProcedureMatch>(widget.pickerPath);
    if (picked == null || !mounted) return;
    setState(() {
      _serviceId = picked.id;
      _serviceName = picked.name;
    });
  }

  Future<void> _save() async {
    final serviceId = _serviceId;
    final date = _date;
    if (serviceId == null || date == null) return;
    final l10n = AppLocalizations.of(context);
    final saved = await ref
        .read(recordActionsProvider.notifier)
        .save(
          _record.id,
          RecordChanges(
            medicalServiceId: serviceId,
            patientExternalId: _externalId.text.trim(),
            patientDocument: _document.text.trim(),
            patientFirstName: _firstName.text.trim(),
            patientLastName: _lastName.text.trim(),
            quantity: AppFormat.parseDecimal(_quantity.text)!,
            unitPrice: AppFormat.parseDecimal(_unitPrice.text)!,
            serviceDate: ColombiaTime.formatDate(date),
            isActive: _active,
            notes: blankToNull(_notes.text),
          ),
        );
    if (!saved || !mounted) return;
    AppSnackbar.show(context, l10n.clinicalRecordEdited);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final required = requiredText(l10n);
    String? positive(String? value) =>
        required(value) ??
        optionalNumber(l10n)(value) ??
        (AppFormat.parseDecimal(value)! > 0
            ? null
            : l10n.clinicalRecordQuantityPositive);
    return WriteForm(
      submission: ref.watch(recordActionsProvider),
      submitLabel: l10n.actionSave,
      timeoutWarning: l10n.writeMaybeSaved,
      onSubmit: _save,
      children: [
        Card(
          child: ListTile(
            minTileHeight: AppSizes.minTouchTarget,
            title: Text(_serviceName ?? l10n.clinicalRecordProcedure),
            subtitle: Text(l10n.clinicalRecordChangeService),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(_pickService()),
          ),
        ),
        LabeledTextField(
          label: l10n.clinicalRecordExternalId,
          controller: _externalId,
          maxLength: 100,
          validator: required,
        ),
        LabeledTextField(
          label: l10n.clinicalRecordDocument,
          controller: _document,
          maxLength: 50,
          validator: required,
        ),
        LabeledTextField(
          label: l10n.clinicalRecordFirstName,
          controller: _firstName,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          validator: required,
        ),
        LabeledTextField(
          label: l10n.clinicalRecordLastName,
          controller: _lastName,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          validator: required,
        ),
        LabeledTextField(
          label: l10n.clinicalRecordQuantity,
          controller: _quantity,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: positive,
        ),
        LabeledTextField(
          label: l10n.clinicalRecordUnitPrice,
          controller: _unitPrice,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) =>
              required(value) ?? optionalNumber(l10n, min: 0)(value),
        ),
        DateField(
          label: l10n.clinicalRecordDate,
          value: _date,
          required: true,
          lastDate: widget.today,
          onChanged: (value) => setState(() => _date = value),
        ),
        TextFormField(
          controller: _notes,
          maxLines: 3,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.clinicalRecordNotes,
            helperText: l10n.clinicalRecordNotesHelp,
            helperMaxLines: 3,
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.clinicalRecordActive),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}
