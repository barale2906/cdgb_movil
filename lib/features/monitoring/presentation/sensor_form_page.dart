import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/warehouse/active_warehouse.dart';
import 'package:sga_bojanini/core/warehouse/zone_repository.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/monitoring/application/monitoring_providers.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_form.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Registrar (sin [sensorId]) o editar un equipo de monitoreo.
class SensorFormPage extends ConsumerWidget {
  const SensorFormPage({super.key, this.sensorId});

  final int? sensorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = sensorId;
    final zones = ref.watch(zonesProvider);
    final warehouses = ref.watch(warehousesProvider);
    final sensor = id == null ? null : ref.watch(sensorProvider(id));

    return FormPage(
      title: id == null ? l10n.sensorNewTitle : l10n.sensorEditTitle,
      sources: [zones, warehouses, ?sensor],
      onRetry: () => ref
        ..invalidate(zonesProvider)
        ..invalidate(warehousesProvider)
        ..invalidate(sensorsProvider),
      builder: (_) => SensorForm(
        zones: zones.value!,
        warehouses: warehouses.value!,
        sensor: sensor?.value,
      ),
    );
  }
}
