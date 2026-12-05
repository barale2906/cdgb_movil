import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/warehouse/zone_labels.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/warehouse/data/warehouse_requests.dart';
import 'package:sga_bojanini/features/warehouse/presentation/code_fields.dart';
import 'package:sga_bojanini/features/warehouse/presentation/range_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

const _defaultType = 'ambient';
const _maxHumidity = 100.0;

/// Mayor temperatura (en valor absoluto) que guarda el servidor.
const _maxTemperature = 999.99;

/// Lo escrito en los campos de una zona.
class ZoneInput {
  ZoneInput({
    String? name,
    String? code,
    String? type,
    double? tempMin,
    double? tempMax,
    double? humidityMin,
    double? humidityMax,
    String? description,
  }) : identity = CodeInput(name: name, code: code),
       type = type ?? _defaultType,
       temperature = RangeInput(tempMin, tempMax),
       humidity = RangeInput(humidityMin, humidityMax),
       description = TextEditingController(text: description);

  final CodeInput identity;
  String type;
  final RangeInput temperature;
  final RangeInput humidity;
  final TextEditingController description;

  ZoneDraft toDraft({
    int? warehouseId,
    List<LocationDraft> locations = const [],
  }) => ZoneDraft(
    warehouseId: warehouseId,
    name: identity.name.text.trim(),
    code: identity.effectiveCode,
    type: type,
    tempMin: AppFormat.parseDecimal(temperature.min.text),
    tempMax: AppFormat.parseDecimal(temperature.max.text),
    humidityMin: AppFormat.parseDecimal(humidity.min.text),
    humidityMax: AppFormat.parseDecimal(humidity.max.text),
    description: blankToNull(description.text),
    locations: locations,
  );

  void dispose() {
    identity.dispose();
    temperature.dispose();
    humidity.dispose();
    description.dispose();
  }
}

class ZoneFields extends StatefulWidget {
  const ZoneFields({
    required this.input,
    super.key,
    this.takenCodes = const [],
    this.fieldError = _noError,
  });

  final ZoneInput input;
  final Iterable<String> takenCodes;

  /// Mensaje del servidor para un campo, si lo hay.
  final String? Function(String field) fieldError;

  static String? _noError(String field) => null;

  @override
  State<ZoneFields> createState() => _ZoneFieldsState();
}

class _ZoneFieldsState extends State<ZoneFields> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final input = widget.input;
    final error = widget.fieldError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        CodeFields(
          input: input.identity,
          takenCodes: widget.takenCodes,
          nameError: error('name'),
          codeError: error('code'),
        ),
        OptionDropdown<String>(
          label: l10n.zoneType,
          options: zoneTypeLabels(l10n),
          value: input.type,
          onChanged: (type) => setState(() => input.type = type ?? input.type),
        ),
        RangeFields(
          input: input.temperature,
          minLabel: l10n.zoneTempMin,
          maxLabel: l10n.zoneTempMax,
          signed: true,
          lowest: -_maxTemperature,
          highest: _maxTemperature,
          minError: error('temp_min'),
          maxError: error('temp_max'),
        ),
        RangeFields(
          input: input.humidity,
          minLabel: l10n.zoneHumidityMin,
          maxLabel: l10n.zoneHumidityMax,
          lowest: 0,
          highest: _maxHumidity,
          minError: error('humidity_min'),
          maxError: error('humidity_max'),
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
