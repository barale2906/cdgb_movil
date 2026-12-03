import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_capacity.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/core/warehouse/zone_labels.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_actions.dart';
import 'package:sga_bojanini/features/warehouse/presentation/capacity_bars.dart';
import 'package:sga_bojanini/features/warehouse/presentation/location_row.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Una zona del almacén: su capacidad, sus ubicaciones y las acciones que
/// permitan los permisos.
class ZoneTile extends ConsumerWidget {
  const ZoneTile({
    required this.warehouseId,
    required this.zone,
    super.key,
    this.details,
  });

  final int warehouseId;
  final ZoneCapacity zone;

  /// Tipo y condiciones, si se pudieron consultar (`zonas.ver`).
  final Zone? details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final busy = ref.watch(warehouseActionsProvider).isSubmitting;
    final info = details;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(zone.name),
          subtitle: Text(
            [
              if (info != null) ?zoneTypeLabels(l10n)[info.type],
              l10n.capacityLocationCount(zone.locations.length),
            ].join(' · '),
          ),
          childrenPadding: const EdgeInsets.all(AppSpacing.md),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (info != null) ...[
              Text(zoneConditions(l10n, info)),
              const SizedBox(height: AppSpacing.sm),
            ],
            CapacityBars(
              volume: zone.capacityVolume,
              weight: zone.capacityWeight,
            ),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (permissions.can('ubicaciones.crear'))
                  TextButton.icon(
                    onPressed: () => unawaited(
                      context.push(
                        WarehousePaths.newLocation(warehouseId, zone.id),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.locationAdd),
                  ),
                if (permissions.canAll(editZonePermissions))
                  TextButton.icon(
                    onPressed: () => unawaited(
                      context.push(
                        WarehousePaths.editZone(warehouseId, zone.id),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(l10n.zoneEdit),
                  ),
                if (permissions.can('zonas.eliminar'))
                  TextButton.icon(
                    onPressed: busy
                        ? null
                        : () => unawaited(_delete(context, ref)),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.zoneDelete),
                  ),
              ],
            ),
            for (final location in zone.locations) ...[
              const Divider(height: AppSpacing.lg),
              LocationRow(warehouseId: warehouseId, location: location),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: l10n.zoneDelete,
      message: [
        l10n.zoneDeleteConfirm(zone.name),
        if (hasStock(zone.capacityVolume, zone.capacityWeight))
          l10n.deleteHasStock,
        l10n.deleteNotChecked,
      ].join(' '),
      confirmLabel: l10n.zoneDelete,
      write: () => ref
          .read(warehouseActionsProvider.notifier)
          .deleteZone(warehouseId, zone.id),
      error: () => ref.read(warehouseActionsProvider).error,
      done: l10n.zoneDeleted,
      timeoutWarning: l10n.warehouseTimeout,
    );
  }
}
