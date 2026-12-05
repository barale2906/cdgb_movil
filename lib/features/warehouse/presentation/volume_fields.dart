import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/field_validators.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Mayor volumen que guarda el servidor.
const _maxVolumeCm3 = 9999999999.99;

/// Volumen de una ubicación y las medidas con las que puede calcularse.
class VolumeInput {
  VolumeInput(double? volume)
    : total = TextEditingController(text: AppFormat.plain(volume));

  final TextEditingController total;
  final height = TextEditingController();
  final width = TextEditingController();
  final length = TextEditingController();

  /// Con las tres medidas escritas, el volumen es su producto.
  void calculate() {
    final sides = [height, width, length]
        .map((side) => AppFormat.parseDecimal(side.text))
        .nonNulls
        .where((side) => side > 0)
        .toList();
    if (sides.length == 3) {
      total.text = AppFormat.plain(sides.reduce((a, b) => a * b));
    }
  }

  void dispose() {
    total.dispose();
    height.dispose();
    width.dispose();
    length.dispose();
  }
}

class VolumeFields extends StatelessWidget {
  const VolumeFields({required this.input, super.key, this.errorText});

  final VolumeInput input;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    Widget side(TextEditingController controller, String label) =>
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          decoration: InputDecoration(labelText: label),
          validator: optionalNumber(l10n, min: 0),
          onChanged: (_) => input.calculate(),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Text(
          l10n.locationDimensionsHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        side(input.height, l10n.locationHeight),
        side(input.width, l10n.locationWidth),
        side(input.length, l10n.locationLength),
        TextFormField(
          controller: input.total,
          keyboardType: keyboard,
          decoration: InputDecoration(
            labelText: l10n.locationVolume,
            errorText: errorText,
          ),
          validator: optionalNumber(l10n, min: 0, max: _maxVolumeCm3),
        ),
      ],
    );
  }
}
