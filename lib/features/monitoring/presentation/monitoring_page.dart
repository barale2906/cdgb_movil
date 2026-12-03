import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/monitoring/application/monitoring_providers.dart';
import 'package:sga_bojanini/features/monitoring/application/sensor_filter.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';
import 'package:sga_bojanini/features/monitoring/presentation/monitoring_labels.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_filter_panel.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Equipos asignados con su última lectura, estado de rango y calibración;
/// con permiso, registro de equipos nuevos.
class MonitoringPage extends ConsumerStatefulWidget {
  const MonitoringPage({super.key});

  @override
  ConsumerState<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends ConsumerState<MonitoringPage> {
  SensorFilter _filter = const SensorFilter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sensors = ref.watch(sensorsProvider);
    final canCreate = ref.watch(
      permissionServiceProvider.select(
        (p) => p.canAll(createSensorPermissions),
      ),
    );
    return Scaffold(
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () => context.push(SensorPaths.newSensor),
              icon: const Icon(Icons.add),
              label: Text(l10n.sensorNew),
            )
          : null,
      body: sensors.when(
        loading: () => const SkeletonList(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(sensorsProvider),
        ),
        data: (items) => items.isEmpty
            ? EmptyState(
                icon: Icons.sensors_off_outlined,
                message: l10n.monitoringEmpty,
              )
            : _list(l10n, items, fabSpace: canCreate),
      ),
    );
  }

  Widget _list(
    AppLocalizations l10n,
    List<Sensor> all, {
    required bool fabSpace,
  }) {
    final visible = _filter.apply(all);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(sensorsProvider.future),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          fabSpace ? AppSpacing.fabClearance : AppSpacing.md,
        ),
        // La primera fila son el aviso y los filtros.
        itemCount: visible.isEmpty ? 2 : visible.length + 1,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: index == 0
              ? SensorFilterPanel(
                  sensors: all,
                  filter: _filter,
                  onChanged: (filter) => setState(() => _filter = filter),
                )
              : visible.isEmpty
              ? Text(l10n.sensorFilterEmpty)
              : SensorTile(sensor: visible[index - 1]),
        ),
      ),
    );
  }
}

class SensorTile extends StatelessWidget {
  const SensorTile({required this.sensor, super.key});

  final Sensor sensor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final last = sensor.lastReading;
    final value = last?.value;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.control),
        onTap: () => context.push(SensorPaths.detail(sensor.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(sensorTypeIcon(sensor.type)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(sensor.name, style: textTheme.titleSmall),
                  ),
                  if (value != null)
                    Text(
                      '${AppFormat.decimal(value)} ${sensor.unit}',
                      style: textTheme.titleMedium,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                [
                  sensor.zone?.warehouseName,
                  sensor.zone?.name,
                ].whereType<String>().join(' · '),
                style: textTheme.bodySmall,
              ),
              Text(
                last?.recordedAt == null
                    ? l10n.sensorNoReadings
                    : '${l10n.sensorLastReading}: '
                          '${AppFormat.dateTime(last!.recordedAt)}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  if (!sensor.isActive)
                    StatusChip(
                      label: l10n.statusInactive,
                      kind: StatusKind.info,
                    ),
                  if (value != null && sensor.hasLimits)
                    RangeChip(outOfRange: sensor.isOutOfRange(value)),
                  if (sensor.calibration != null)
                    CalibrationChip(
                      status: sensor.calibration!.status,
                      daysLeft: sensor.calibration!.daysLeft,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
