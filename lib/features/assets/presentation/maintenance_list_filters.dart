import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/clock/clock.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/features/assets/application/assets_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset_enums.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_labels.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Filtros del cronograma que no son de estado.
@immutable
class MaintenanceExtraFilters {
  const MaintenanceExtraFilters({this.type, this.assetType, this.siteId});

  final MaintenanceType? type;
  final AssetType? assetType;
  final int? siteId;

  bool get isEmpty => type == null && assetType == null && siteId == null;
}

/// Abre los filtros por tipo, clase de equipo y sede. El icono cambia cuando
/// hay alguno aplicado.
class MaintenanceFiltersButton extends StatelessWidget {
  const MaintenanceFiltersButton({
    required this.filters,
    required this.onChanged,
    super.key,
  });

  final MaintenanceExtraFilters filters;
  final ValueChanged<MaintenanceExtraFilters> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).maintenanceFilters,
    icon: Icon(filters.isEmpty ? Icons.filter_list : Icons.filter_list_alt),
    isSelected: !filters.isEmpty,
    onPressed: () => unawaited(_open(context)),
  );

  Future<void> _open(BuildContext context) async {
    final chosen = await showModalBottomSheet<MaintenanceExtraFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FiltersSheet(initial: filters),
    );
    if (chosen != null) onChanged(chosen);
  }
}

class _FiltersSheet extends ConsumerStatefulWidget {
  const _FiltersSheet({required this.initial});

  final MaintenanceExtraFilters initial;

  @override
  ConsumerState<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends ConsumerState<_FiltersSheet> {
  late MaintenanceType? _type = widget.initial.type;
  late AssetType? _assetType = widget.initial.assetType;
  late int? _siteId = widget.initial.siteId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Sin los catálogos (cargando o sin permiso) no se filtra por sede.
    final sites = ref.watch(assetFiltersProvider).value?.sites ?? const [];
    const gap = SizedBox(height: AppSpacing.md);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OptionDropdown<MaintenanceType>(
            label: l10n.maintenanceType,
            nullLabel: l10n.maintenanceFilterAny,
            options: {
              for (final type in MaintenanceType.values)
                if (type != MaintenanceType.unknown)
                  type: maintenanceTypeLabel(l10n, type),
            },
            value: _type,
            onChanged: (value) => setState(() => _type = value),
          ),
          gap,
          OptionDropdown<AssetType>(
            label: l10n.maintenanceFilterAssetType,
            nullLabel: l10n.maintenanceFilterAny,
            options: {
              for (final type in [AssetType.biomedical, AssetType.computing])
                type: assetTypeLabel(l10n, type),
            },
            value: _assetType,
            onChanged: (value) => setState(() => _assetType = value),
          ),
          if (sites.isNotEmpty) ...[
            gap,
            OptionDropdown<int>(
              label: l10n.siteField,
              nullLabel: l10n.maintenanceFilterAny,
              options: {for (final site in sites) site.id: site.name},
              value: _siteId,
              onChanged: (value) => setState(() => _siteId = value),
            ),
          ],
          gap,
          BojaniButton(
            label: l10n.maintenanceFiltersApply,
            onPressed: () => Navigator.of(context).pop(
              MaintenanceExtraFilters(
                type: _type,
                assetType: _assetType,
                siteId: _siteId,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          BojaniButton(
            label: l10n.maintenanceFiltersClear,
            kind: BojaniButtonKind.tertiary,
            onPressed: () =>
                Navigator.of(context).pop(const MaintenanceExtraFilters()),
          ),
        ],
      ),
    );
  }
}

/// Mes del cronograma: sin elegir se ven todas las fechas.
class MaintenanceMonthSelector extends ConsumerWidget {
  const MaintenanceMonthSelector({
    required this.month,
    required this.onChanged,
    super.key,
  });

  final DateTime? month;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = month;
    // Desde "todas las fechas" las flechas parten del mes actual.
    void move(int delta) {
      final base = current ?? ColombiaTime.now(ref.read(clockProvider));
      onChanged(
        DateTime(base.year, base.month + (current == null ? 0 : delta)),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.maintenancePreviousMonth,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => move(-1),
          ),
          Expanded(
            child: Text(
              current == null
                  ? l10n.maintenanceAllDates
                  : MaterialLocalizations.of(context).formatMonthYear(current),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (current != null)
            IconButton(
              tooltip: l10n.maintenanceAllDates,
              icon: const Icon(Icons.close),
              onPressed: () => onChanged(null),
            ),
          IconButton(
            tooltip: l10n.maintenanceNextMonth,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => move(1),
          ),
        ],
      ),
    );
  }
}
