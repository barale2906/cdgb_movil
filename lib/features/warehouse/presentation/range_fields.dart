import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Texto de un rango mínimo–máximo opcional.
class RangeInput {
  RangeInput(double? min, double? max)
    : min = TextEditingController(text: AppFormat.plain(min)),
      max = TextEditingController(text: AppFormat.plain(max));

  final TextEditingController min;
  final TextEditingController max;

  void dispose() {
    min.dispose();
    max.dispose();
  }
}

/// Campos mínimo y máximo, uno debajo del otro para que quepan con el texto
/// ampliado.
class RangeFields extends StatelessWidget {
  const RangeFields({
    required this.input,
    required this.minLabel,
    required this.maxLabel,
    super.key,
    this.signed = false,
    this.lowest,
    this.highest,
    this.minError,
    this.maxError,
  });

  final RangeInput input;
  final String minLabel;
  final String maxLabel;

  /// Admite valores negativos (temperaturas).
  final bool signed;
  final double? lowest;
  final double? highest;
  final String? minError;
  final String? maxError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keyboard = TextInputType.numberWithOptions(
      decimal: true,
      signed: signed,
    );
    return Column(
      spacing: AppSpacing.md,
      children: [
        TextFormField(
          controller: input.min,
          keyboardType: keyboard,
          decoration: InputDecoration(labelText: minLabel, errorText: minError),
          validator: optionalNumber(l10n, min: lowest, max: highest),
        ),
        TextFormField(
          controller: input.max,
          keyboardType: keyboard,
          decoration: InputDecoration(labelText: maxLabel, errorText: maxError),
          validator: optionalNumber(
            l10n,
            min: lowest,
            max: highest,
            atLeast: () => input.min.text,
          ),
        ),
      ],
    );
  }
}
