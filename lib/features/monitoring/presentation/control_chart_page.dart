import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/colombia_time.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/choice_filter_bar.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/core/widgets/line_chart_view.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/monitoring/application/monitoring_providers.dart';
import 'package:sga_bojanini/features/monitoring/data/control_chart.dart';
import 'package:sga_bojanini/features/monitoring/presentation/monitoring_labels.dart';
import 'package:sga_bojanini/features/monitoring/presentation/sensor_readings_section.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Control estadístico del equipo: capacidad del proceso (Cp, Cpk), límites
/// de control y lecturas que se salen de ellos.
class ControlChartPage extends ConsumerStatefulWidget {
  const ControlChartPage({required this.sensorId, super.key});

  final int sensorId;

  @override
  ConsumerState<ControlChartPage> createState() => _ControlChartPageState();
}

class _ControlChartPageState extends ConsumerState<ControlChartPage> {
  MonitoringPeriod _period = MonitoringPeriod.month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final range = SensorRange(widget.sensorId, _period);
    final chart = ref.watch(controlChartProvider(range));
    final unit = ref.watch(sensorProvider(widget.sensorId)).value?.unit ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(l10n.controlTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            const SizedBox(height: AppSpacing.sm),
            ChoiceFilterBar<MonitoringPeriod>(
              options: periodLabels(l10n),
              selected: _period,
              onSelected: (value) => setState(() => _period = value),
            ),
            Expanded(
              child: chart.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () => ref.invalidate(controlChartProvider(range)),
                ),
                data: (data) => RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(controlChartProvider(range).future),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: data.hasLimits
                        ? [_Results(chart: data, unit: unit)]
                        : [Text(l10n.controlNotEnough)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.chart, required this.unit});

  final ControlChart chart;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    String number(double? value) =>
        value == null ? l10n.notAvailable : AppFormat.decimal(value);
    String measure(double? value) => '${number(value)} $unit';
    final points = [
      for (final reading in chart.readings)
        if (reading.value != null &&
            ColombiaTime.parse(reading.recordedAt) != null)
          ChartPoint(
            time: ColombiaTime.parse(reading.recordedAt)!,
            value: reading.value!,
          ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusChip(
          label: chart.processCapable
              ? l10n.controlCapable
              : l10n.controlNotCapable,
          kind: chart.processCapable ? StatusKind.success : StatusKind.warning,
          icon: chart.processCapable
              ? Icons.check_circle_outline
              : Icons.warning_amber_outlined,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.controlCapableHelp, style: textTheme.bodySmall),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          children: [
            ReadingStat(label: l10n.controlMean, value: measure(chart.mean)),
            ReadingStat(label: l10n.controlStdDev, value: number(chart.stdDev)),
            ReadingStat(label: l10n.controlCp, value: number(chart.cp)),
            ReadingStat(label: l10n.controlCpk, value: number(chart.cpk)),
            ReadingStat(label: l10n.statCount, value: '${chart.totalReadings}'),
            ReadingStat(
              label: l10n.controlOutCount,
              value: '${chart.outOfControlCount}',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        LineChartView(
          points: points,
          min: chart.lcl,
          max: chart.ucl,
          unit: unit,
          semanticLabel: l10n.controlChartLabel(
            measure(chart.lcl),
            measure(chart.ucl),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        InfoRow(label: l10n.controlUcl, value: measure(chart.ucl)),
        InfoRow(label: l10n.controlUwl, value: measure(chart.uwl)),
        InfoRow(label: l10n.controlLwl, value: measure(chart.lwl)),
        InfoRow(label: l10n.controlLcl, value: measure(chart.lcl)),
        if (chart.outOfControlReadings.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.controlOutTitle, style: textTheme.titleSmall),
          for (final reading in chart.outOfControlReadings)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.warning_amber_outlined),
              title: Text(measure(reading.value)),
              subtitle: Text(
                [
                  AppFormat.dateTime(reading.recordedAt),
                  if (reading.deviation != null)
                    l10n.controlDeviation(number(reading.deviation)),
                ].join(' · '),
              ),
            ),
        ],
      ],
    );
  }
}
