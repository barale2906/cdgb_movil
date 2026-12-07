import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/features/assets/application/maintenance_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_actions_flow.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Orden de mantenimiento en una lista, con su menú de acciones. Con
/// [showAsset] encabeza el equipo (cronograma); sin él, el tipo (ficha).
class MaintenanceTile extends ConsumerWidget {
  const MaintenanceTile(
    this.item, {
    super.key,
    this.showAsset = true,
    this.readOnly = false,
  });

  final AssetMaintenance item;
  final bool showAsset;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final type = maintenanceTypeLabel(l10n, item.type);
    final origin = item.planId == null
        ? l10n.maintenanceOriginOneOff
        : l10n.maintenanceOriginPlan;
    final completed = item.status == MaintenanceStatus.completed;
    // Mantiene vivo el controlador mientras el servidor responde.
    final busy = ref.watch(maintenanceActionsProvider).isSubmitting;
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(
          showAsset ? item.asset?.name ?? l10n.notAvailable : type,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                if (showAsset) type,
                if (showAsset) ?item.asset?.code,
                origin,
              ].join(' · '),
            ),
            if (item.scheduledDate case final date?)
              Text(l10n.maintenanceScheduledFor(AppFormat.date(date))),
            if (item.performedAt case final date?)
              Text(l10n.maintenancePerformedOn(AppFormat.date(date))),
            if (item.responsibleName case final name?) Text(name),
            if (completed)
              Text(
                [
                  maintenanceResultLabel(l10n, item.resultType),
                  if (item.documentsCount > 0)
                    l10n.maintenanceSupportsCount(item.documentsCount),
                ].join(' · '),
              ),
            const SizedBox(height: AppSpacing.xs),
            MaintenanceStatusChip(maintenance: item),
          ],
        ),
        trailing: ActionMenu(
          tooltip: l10n.maintenanceActionsMenu,
          enabled: !busy,
          actions: maintenanceMenuActions(
            context,
            ref,
            item,
            readOnly: readOnly,
          ),
        ),
        onTap: () => context.push('/maintenance/${item.id}'),
      ),
    );
  }
}
