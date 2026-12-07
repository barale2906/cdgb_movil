import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/models/named_ref.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/inventory/application/lookup_providers.dart';
import 'package:sga_bojanini/features/inventory/data/movement_document.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

const _costCentersPermission = 'centros_costo.ver';

/// Centro de costo opcional de una entrada. El de la orden de compra viene
/// precargado; sin permiso para listar centros solo se muestra ese.
class EntryCostCenterField extends ConsumerWidget {
  const EntryCostCenterField({
    required this.value,
    required this.fromOrder,
    required this.onChanged,
    super.key,
  });

  final int? value;
  final NamedRef? fromOrder;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canList = ref.watch(
      permissionServiceProvider.select((p) => p.can(_costCentersPermission)),
    );
    final preset = fromOrder;
    if (!canList) {
      if (preset == null) return const SizedBox.shrink();
      return InputDecorator(
        decoration: InputDecoration(labelText: l10n.fieldCostCenter),
        child: Text(preset.name),
      );
    }
    final centers = ref.watch(costCentersProvider);
    final labels = {
      if (preset != null) preset.id: preset.name,
      for (final center in centers.value ?? const <CostCenterRef>[])
        center.id: [?center.code, center.name].join(' · '),
    };
    return AsyncOptionDropdown<int>(
      label: l10n.fieldCostCenter,
      options: centers.whenData((_) => labels.keys.toList()),
      labelOf: (id) => labels[id]!,
      value: value,
      nullLabel: l10n.selectOption,
      onRetry: () => ref.invalidate(costCentersProvider),
      onChanged: onChanged,
    );
  }
}
