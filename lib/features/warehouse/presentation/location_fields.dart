import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/code_fields.dart';
import 'package:sga_bojanini/features/warehouse/presentation/volume_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Mayor peso que guarda el servidor.
const _maxWeightKg = 99999999.99;

/// Lo escrito en los campos de una ubicación.
class LocationInput {
  LocationInput({
    String? name,
    String? code,
    double? volumeCm3,
    double? maxWeightKg,
    String? description,
  }) : identity = CodeInput(name: name, code: code),
       volume = VolumeInput(volumeCm3),
       weight = TextEditingController(text: AppFormat.plain(maxWeightKg)),
       description = TextEditingController(text: description);

  final CodeInput identity;
  final VolumeInput volume;
  final TextEditingController weight;
  final TextEditingController description;

  LocationDraft toDraft({int? zoneId}) => LocationDraft(
    zoneId: zoneId,
    name: identity.name.text.trim(),
    code: identity.effectiveCode,
    volumeCm3: AppFormat.parseDecimal(volume.total.text),
    maxWeightKg: AppFormat.parseDecimal(weight.text),
    description: blankToNull(description.text),
  );

  void dispose() {
    identity.dispose();
    volume.dispose();
    weight.dispose();
    description.dispose();
  }
}

class LocationFields extends StatelessWidget {
  const LocationFields({
    required this.input,
    super.key,
    this.takenCodes = const [],
    this.fieldError = _noError,
  });

  final LocationInput input;
  final Iterable<String> takenCodes;

  /// Mensaje del servidor para un campo, si lo hay.
  final String? Function(String field) fieldError;

  static String? _noError(String field) => null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        CodeFields(
          input: input.identity,
          takenCodes: takenCodes,
          nameError: fieldError('name'),
          codeError: fieldError('code'),
        ),
        VolumeFields(input: input.volume, errorText: fieldError('volume_cm3')),
        TextFormField(
          controller: input.weight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.locationMaxWeight,
            errorText: fieldError('max_weight_kg'),
          ),
          validator: optionalNumber(l10n, min: 0, max: _maxWeightKg),
        ),
        TextFormField(
          controller: input.description,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.fieldDescription),
        ),
      ],
    );
  }
}
