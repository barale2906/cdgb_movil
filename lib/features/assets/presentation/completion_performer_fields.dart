import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/models/named_ref.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/assets/data/asset_catalogs.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Quién ejecutó el mantenimiento: un técnico propio, o un proveedor y el
/// nombre de su técnico. Aquí todo es obligatorio.
class CompletionPerformerFields extends StatelessWidget {
  const CompletionPerformerFields({
    required this.filters,
    required this.internal,
    required this.technician,
    required this.supplier,
    required this.externalName,
    required this.onInternal,
    required this.onTechnician,
    required this.onSupplier,
    super.key,
  });

  final AssetFilters filters;
  final bool internal;
  final NamedRef? technician;
  final NamedRef? supplier;
  final TextEditingController externalName;
  final ValueChanged<bool> onInternal;
  final ValueChanged<NamedRef?> onTechnician;
  final ValueChanged<NamedRef?> onSupplier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(Object? value) =>
        value == null || value == '' ? l10n.validationRequired : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(l10n.maintenanceInternal)),
            ButtonSegment(value: false, label: Text(l10n.maintenanceExternal)),
          ],
          selected: {internal},
          onSelectionChanged: (s) => onInternal(s.first),
        ),
        const SizedBox(height: AppSpacing.md),
        if (internal)
          OptionDropdown<NamedRef>(
            label: l10n.maintenanceTechnician,
            options: {for (final u in filters.users) u: u.name},
            value: technician,
            validator: required,
            onChanged: onTechnician,
          )
        else ...[
          OptionDropdown<NamedRef>(
            label: l10n.assetSupplier,
            options: {for (final s in filters.suppliers) s: s.name},
            value: supplier,
            validator: required,
            onChanged: onSupplier,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: externalName,
            decoration: InputDecoration(
              labelText: l10n.maintenanceExternalTechnician,
            ),
            validator: required,
          ),
        ],
      ],
    );
  }
}
