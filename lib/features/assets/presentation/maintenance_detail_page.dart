import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/assets/application/maintenance_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/data/maintenance_requests.dart';
import 'package:sga_bojanini/features/assets/presentation/asset_signatures_section.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_detail_actions.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_labels.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_supports_section.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Mantenimiento: datos, ejecución, firmas, soportes y acciones.
class MaintenanceDetailPage extends ConsumerWidget {
  const MaintenanceDetailPage({required this.maintenanceId, super.key});

  final int maintenanceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = ref.watch(maintenanceDetailProvider(maintenanceId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.maintenanceDetailTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: item.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(maintenanceDetailProvider(maintenanceId)),
                ),
                data: (data) => RefreshIndicator(
                  onRefresh: () => ref.refresh(
                    maintenanceDetailProvider(maintenanceId).future,
                  ),
                  child: _Content(item: data),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.item});

  final AssetMaintenance item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    // Mantiene vivo el controlador mientras el servidor responde.
    ref.watch(maintenanceActionsProvider);
    String? date(String? raw) => raw == null ? null : AppFormat.date(raw);
    String? dateTime(String? raw) =>
        raw == null ? null : AppFormat.dateTime(raw);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                maintenanceTypeLabel(l10n, item.type),
                style: textTheme.titleMedium,
              ),
            ),
            MaintenanceStatusChip(maintenance: item),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (item.asset != null)
          Card(
            child: ListTile(
              title: Text(item.asset!.name ?? l10n.notAvailable),
              subtitle: Text(
                [item.asset!.code, item.asset!.location].nonNulls.join(' · '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/assets/${item.asset!.id}'),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        InfoRow(
          label: l10n.maintenanceOrigin,
          value: item.planId == null
              ? l10n.maintenanceOriginOneOff
              : l10n.maintenanceOriginPlan,
        ),
        InfoRow(
          label: l10n.maintenanceScheduledDate,
          value: date(item.scheduledDate),
        ),
        InfoRow(
          label: l10n.maintenanceStartedAt,
          value: dateTime(item.startedAt),
        ),
        InfoRow(
          label: l10n.maintenancePerformedAt,
          value: dateTime(item.performedAt),
        ),
        InfoRow(
          label: l10n.maintenanceReportedFailure,
          value: item.reportedFailure,
        ),
        InfoRow(
          label: l10n.maintenancePerformedByType,
          value: item.performedByType == null
              ? null
              : Performer.parse(item.performedByType) == Performer.external
              ? l10n.maintenanceExternal
              : l10n.maintenanceInternal,
        ),
        InfoRow(
          label: l10n.maintenanceTechnician,
          value: item.technician?.name ?? item.externalTechnicianName,
        ),
        InfoRow(label: l10n.assetSupplier, value: item.supplier?.name),
        InfoRow(
          label: l10n.maintenanceActivities,
          value: item.activitiesPerformed,
        ),
        InfoRow(label: l10n.maintenanceFindings, value: item.findings),
        InfoRow(
          label: l10n.maintenanceRecommendations,
          value: item.recommendations,
        ),
        InfoRow(
          label: l10n.maintenanceResult,
          value: item.result == null
              ? null
              : maintenanceResultLabel(l10n, item.resultType),
        ),
        InfoRow(
          label: l10n.maintenanceCost,
          value: item.cost == null ? null : AppFormat.cop(item.cost!),
        ),
        InfoRow(
          label: l10n.maintenanceRegisteredBy,
          value: item.registeredBy?.name,
        ),
        InfoRow(label: l10n.transferCancelReason, value: item.cancelReason),
        if (item.partsReplaced.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.maintenanceParts, style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final part in item.partsReplaced)
            Card(
              child: ListTile(
                title: Text(part.name),
                subtitle: Text(
                  l10n.orderQuantity(AppFormat.decimal(part.quantity ?? 0)),
                ),
                trailing: part.cost == null
                    ? null
                    : Text(AppFormat.cop(part.cost!)),
              ),
            ),
        ],
        AssetSignaturesSection(item.signatures),
        MaintenanceSupportsSection(item: item),
        const SizedBox(height: AppSpacing.lg),
        MaintenanceDetailActions(item: item),
      ],
    );
  }
}
