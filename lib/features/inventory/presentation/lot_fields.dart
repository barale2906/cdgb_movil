import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/warehouse/location_options.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Datos del lote que entra: dónde queda, su número y sus fechas.
class LotDetails {
  final number = TextEditingController();
  final notes = TextEditingController();
  LocationOption? location;
  DateTime? expiration;
  DateTime? manufacturing;

  String? get trimmedNotes =>
      notes.text.trim().isEmpty ? null : notes.text.trim();

  void dispose() {
    number.dispose();
    notes.dispose();
  }
}

/// Ubicación, lote y fechas de una línea de entrada.
class LotFields extends ConsumerWidget {
  const LotFields({
    required this.details,
    required this.warehouseId,
    required this.onChanged,
    super.key,
  });

  final LotDetails details;
  final int warehouseId;

  /// Se eligió una ubicación o una fecha: quien lo contiene se redibuja.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AsyncOptionDropdown<LocationOption>(
          label: l10n.fieldLocation,
          options: ref.watch(locationOptionsProvider(warehouseId)),
          labelOf: (option) => option.label,
          value: details.location,
          emptyMessage: l10n.noLocations,
          onRetry: () => ref.invalidate(locationOptionsProvider(warehouseId)),
          onChanged: (option) {
            details.location = option;
            onChanged();
          },
          validator: (option) =>
              option == null ? l10n.validationRequired : null,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: details.number,
          decoration: InputDecoration(labelText: l10n.fieldLot),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? l10n.validationRequired : null,
        ),
        const SizedBox(height: AppSpacing.md),
        DateField(
          label: l10n.fieldExpiration,
          required: true,
          value: details.expiration,
          onChanged: (date) {
            details.expiration = date;
            onChanged();
          },
        ),
        const SizedBox(height: AppSpacing.md),
        DateField(
          label: l10n.fieldManufacturing,
          value: details.manufacturing,
          lastDate: DateTime.now(),
          onChanged: (date) {
            details.manufacturing = date;
            onChanged();
          },
        ),
      ],
    );
  }
}
