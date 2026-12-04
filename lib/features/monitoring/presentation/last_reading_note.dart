import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/monitoring/application/monitoring_providers.dart';
import 'package:sga_bojanini/features/monitoring/data/monitoring_models.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Último registro del equipo, para compararlo con el que se va a escribir.
/// Si no se puede consultar, usa el que traía la lista.
class LastReadingNote extends ConsumerWidget {
  const LastReadingNote({required this.sensor, super.key});

  final Sensor sensor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final latest = ref.watch(latestReadingProvider(sensor.id));
    if (latest.isLoading && !latest.hasValue) return Text(l10n.readingLoading);
    final reading = latest.hasValue ? latest.value : sensor.lastReading;
    final value = reading?.value;
    if (reading == null || value == null) return Text(l10n.sensorNoReadings);
    return Text(
      l10n.readingLast(
        [
          '${AppFormat.decimal(value)} ${sensor.unit}',
          AppFormat.dateTime(reading.recordedAt),
          ?reading.userName,
        ].join(' · '),
      ),
    );
  }
}
