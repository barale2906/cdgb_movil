import 'package:flutter/material.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/alert_banner.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/monitoring/application/sensor_filter.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';
import 'package:sga_bojanini/features/monitoring/presentation/monitoring_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Aviso de calibraciones pendientes y filtros de la lista de equipos. Las
/// opciones salen de los equipos ya descargados.
class SensorFilterPanel extends StatelessWidget {
  const SensorFilterPanel({
    required this.sensors,
    required this.filter,
    required this.onChanged,
    super.key,
  });

  final List<Sensor> sensors;
  final SensorFilter filter;
  final ValueChanged<SensorFilter> onChanged;

  int _count(String status) => sensors
      .where((s) => s.isActive && s.calibration?.status == status)
      .length;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expired = _count('expired');
    final expiring = _count('expiring');
    final missing = _count('missing');
    final warehouses = <int, String>{
      for (final s in sensors)
        if (s.zone?.warehouseId != null)
          s.zone!.warehouseId!: s.zone!.warehouseName ?? '',
    };
    final zones = <int, String>{
      for (final s in sensors)
        if (s.zone != null &&
            (filter.warehouseId == null ||
                s.zone!.warehouseId == filter.warehouseId))
          s.zone!.id: s.zone!.name ?? '',
    };
    const gap = SizedBox(height: AppSpacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (expired + expiring + missing > 0) ...[
          AlertBanner(
            message: l10n.sensorCalibrationIssues(expired, expiring, missing),
            kind: StatusKind.warning,
            icon: Icons.verified_outlined,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        ExpansionTile(
          leading: const Icon(Icons.filter_list),
          title: Text(
            filter.activeCount == 0
                ? l10n.sensorFilters
                : l10n.sensorFiltersActive(filter.activeCount),
          ),
          childrenPadding: const EdgeInsets.all(AppSpacing.sm),
          children: [
            OptionDropdown<int>(
              label: l10n.sensorWarehouse,
              nullLabel: l10n.sensorFilterAll,
              options: warehouses,
              value: filter.warehouseId,
              onChanged: (id) => onChanged(filter.withWarehouse(id)),
            ),
            gap,
            OptionDropdown<int>(
              label: l10n.sensorZoneField,
              nullLabel: l10n.sensorFilterAll,
              options: zones,
              value: filter.zoneId,
              onChanged: (id) => onChanged(filter.withZone(id)),
            ),
            gap,
            OptionDropdown<SensorType>(
              label: l10n.sensorFilterType,
              nullLabel: l10n.sensorFilterAll,
              options: {
                for (final type in selectableSensorTypes)
                  type: sensorTypeLabel(l10n, type),
              },
              value: filter.type,
              onChanged: (type) => onChanged(filter.withType(type)),
            ),
            gap,
            OptionDropdown<String>(
              label: l10n.sensorFilterCalibration,
              nullLabel: l10n.sensorFilterAll,
              options: calibrationStatusLabels(l10n),
              value: filter.calibration,
              onChanged: (status) => onChanged(filter.withCalibration(status)),
            ),
          ],
        ),
      ],
    );
  }
}
