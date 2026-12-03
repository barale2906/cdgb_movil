import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_capacity.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/warehouse/application/warehouse_actions.dart';
import 'package:sga_bojanini/features/warehouse/presentation/capacity_bars.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// La capacidad registra volumen o peso ocupado.
bool hasStock(VolumeUsage volume, WeightUsage weight) =>
    volume.usedCm3 > 0 || weight.usedKg > 0;

enum _LocationOption { edit, delete }

/// Una ubicación: nombre, código, ocupación y acciones.
class LocationRow extends ConsumerWidget {
  const LocationRow({
    required this.warehouseId,
    required this.location,
    super.key,
  });

  final int warehouseId;
  final LocationCapacity location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final busy = ref.watch(warehouseActionsProvider).isSubmitting;
    final options = {
      if (permissions.canAll(editLocationPermissions))
        _LocationOption.edit: l10n.locationEdit,
      if (permissions.can('ubicaciones.eliminar'))
        _LocationOption.delete: l10n.locationDelete,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                location.code == null
                    ? location.name
                    : '${location.name} · ${location.code}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            if (options.isNotEmpty)
              PopupMenuButton<_LocationOption>(
                tooltip: l10n.locationOptions(location.name),
                enabled: !busy,
                onSelected: (option) => unawaited(switch (option) {
                  _LocationOption.edit => context.push(
                    WarehousePaths.editLocation(warehouseId, location.id),
                  ),
                  _LocationOption.delete => _delete(context, ref),
                }),
                itemBuilder: (_) => [
                  for (final entry in options.entries)
                    PopupMenuItem(value: entry.key, child: Text(entry.value)),
                ],
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        CapacityBars(
          volume: location.capacityVolume,
          weight: location.capacityWeight,
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: l10n.locationDelete,
      message: [
        l10n.locationDeleteConfirm(location.name),
        if (hasStock(location.capacityVolume, location.capacityWeight))
          l10n.deleteHasStock,
        l10n.deleteNotChecked,
      ].join(' '),
      confirmLabel: l10n.locationDelete,
      write: () => ref
          .read(warehouseActionsProvider.notifier)
          .deleteLocation(warehouseId, location.id),
      error: () => ref.read(warehouseActionsProvider).error,
      done: l10n.locationDeleted,
      timeoutWarning: l10n.warehouseTimeout,
    );
  }
}
