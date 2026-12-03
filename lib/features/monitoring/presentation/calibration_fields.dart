import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/clock/clock.dart';
import 'package:sga_bojanini/core/files/file_picker_gateway.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/core/widgets/attachment_source_sheet.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/monitoring/data/sensor_requests.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Lo que la persona ha escrito de un certificado. Lo posee el formulario que
/// muestra [CalibrationFields] y debe llamar a [dispose].
class CalibrationInput {
  PickedFile? file;
  DateTime? expiresAt;
  DateTime? calibratedAt;
  final number = TextEditingController();
  final laboratory = TextEditingController();
  final notes = TextEditingController();

  /// Solo tras validar el formulario: exige archivo y vencimiento.
  CalibrationDraft? get draft {
    final picked = file;
    final expires = expiresAt;
    if (picked == null || expires == null) return null;
    return CalibrationDraft(
      file: picked,
      expiresAt: expires,
      calibratedAt: calibratedAt,
      certificateNumber: number.text,
      laboratory: laboratory.text,
      notes: notes.text,
    );
  }

  void dispose() {
    number.dispose();
    laboratory.dispose();
    notes.dispose();
  }
}

/// Campos de un certificado de calibración: archivo, fechas y datos del
/// laboratorio.
class CalibrationFields extends ConsumerStatefulWidget {
  const CalibrationFields({
    required this.input,
    super.key,
    this.errors,
    this.errorPrefix = '',
  });

  final CalibrationInput input;

  /// Errores 422 del servidor; sus claves llevan [errorPrefix].
  final ValidationException? errors;
  final String errorPrefix;

  @override
  ConsumerState<CalibrationFields> createState() => _CalibrationFieldsState();
}

class _CalibrationFieldsState extends ConsumerState<CalibrationFields> {
  CalibrationInput get _input => widget.input;

  String? _serverError(String field) =>
      widget.errors?.firstErrorFor('${widget.errorPrefix}$field');

  Future<void> _pickFile(FormFieldState<PickedFile> field) async {
    final file = await pickAttachment(context, ref);
    if (file == null || !mounted) return;
    setState(() => _input.file = file);
    field.didChange(file);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final errorStyle = textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.error,
    );
    final today = ColombiaTime.now(ref.watch(clockProvider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormField<PickedFile>(
          validator: (_) =>
              _input.file == null ? l10n.calibrationFileRequired : null,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.calibrationFile, style: textTheme.titleSmall),
              if (_input.file != null) Text(_input.file!.name),
              const SizedBox(height: AppSpacing.xs),
              BojaniButton(
                label: _input.file == null
                    ? l10n.calibrationChooseFile
                    : l10n.calibrationChangeFile,
                icon: Icons.attach_file,
                kind: BojaniButtonKind.secondary,
                onPressed: () => unawaited(_pickFile(field)),
              ),
              if (field.errorText ?? _serverError('file') case final error?)
                Text(error, style: errorStyle),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DateField(
          label: l10n.calibrationExpiresAt,
          required: true,
          value: _input.expiresAt,
          firstDate: _input.calibratedAt,
          onChanged: (date) => setState(() => _input.expiresAt = date),
        ),
        if (_serverError('expires_at') case final error?)
          Text(error, style: errorStyle),
        const SizedBox(height: AppSpacing.md),
        DateField(
          label: l10n.calibrationCalibratedAt,
          value: _input.calibratedAt,
          lastDate: today,
          onChanged: (date) => setState(() => _input.calibratedAt = date),
        ),
        FormField<bool>(
          validator: (_) =>
              _datesOutOfOrder ? l10n.calibrationDatesOrder : null,
          builder: (_) => _datesOutOfOrder
              ? Text(l10n.calibrationDatesOrder, style: errorStyle)
              : const SizedBox.shrink(),
        ),
        if (_serverError('calibrated_at') case final error?)
          Text(error, style: errorStyle),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _input.number,
          maxLength: 100,
          decoration: InputDecoration(
            labelText: l10n.calibrationNumber,
            errorText: _serverError('certificate_number'),
          ),
        ),
        TextFormField(
          controller: _input.laboratory,
          maxLength: 150,
          decoration: InputDecoration(
            labelText: l10n.calibrationLaboratory,
            errorText: _serverError('laboratory'),
          ),
        ),
        TextFormField(
          controller: _input.notes,
          maxLength: 1000,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: l10n.calibrationNotes,
            errorText: _serverError('notes'),
          ),
        ),
      ],
    );
  }

  bool get _datesOutOfOrder {
    final expires = _input.expiresAt;
    final calibrated = _input.calibratedAt;
    return expires != null &&
        calibrated != null &&
        expires.isBefore(calibrated);
  }
}
