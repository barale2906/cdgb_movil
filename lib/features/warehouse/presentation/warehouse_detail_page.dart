import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/warehouse/active_warehouse.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_capacity.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_capacity_provider.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_summary.dart';
import 'package:sga_bojanini/core/warehouse/zone.dart';
import 'package:sga_bojanini/core/warehouse/zone_repository.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/features/warehouse/presentation/capacity_bars.dart';
import 'package:sga_bojanini/features/warehouse/presentation/location_row.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_menu.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_paths.dart';
import 'package:sga_bojanini/features/warehouse/presentation/zone_tile.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Detalle de un almacén: datos básicos y capacidad por zona y ubicación.
class WarehouseDetailPage extends ConsumerWidget {
  const WarehouseDetailPage({required this.warehouseId, super.key});

  final int warehouseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final capacity = ref.watch(warehouseCapacityProvider(warehouseId));
    final summary = ref
        .watch(warehousesProvider)
        .value
        ?.where((w) => w.id == warehouseId)
        .firstOrNull;

    final permissions = ref.watch(permissionServiceProvider);
    final tree = capacity.value;
    final name = summary?.name ?? tree?.name;
    // Tipo y condiciones de cada zona: complemento que no bloquea la vista.
    final zones = permissions.can('zonas.ver')
        ? ref.watch(zonesProvider).value ?? const <Zone>[]
        : const <Zone>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(name ?? l10n.warehouseDetailTitle),
        actions: [
          if (tree != null)
            WarehouseMenu(
              warehouseId: warehouseId,
              name: name ?? tree.name,
              hasStock: hasStock(tree.capacityVolume, tree.capacityWeight),
            ),
        ],
      ),
      floatingActionButton: permissions.can('zonas.crear') && tree != null
          ? FloatingActionButton.extended(
              onPressed: () => unawaited(
                context.push(WarehousePaths.newZone(warehouseId)),
              ),
              icon: const Icon(Icons.add),
              label: Text(l10n.zoneAdd),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: capacity.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(warehouseCapacityProvider(warehouseId)),
                ),
                data: (data) => RefreshIndicator(
                  onRefresh: () => ref.refresh(
                    warehouseCapacityProvider(warehouseId).future,
                  ),
                  child: _Content(
                    warehouseId: warehouseId,
                    summary: summary,
                    capacity: data,
                    zones: {for (final zone in zones) zone.id: zone},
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

class _Content extends StatelessWidget {
  const _Content({
    required this.warehouseId,
    required this.summary,
    required this.capacity,
    required this.zones,
  });

  final int warehouseId;
  final WarehouseSummary? summary;
  final WarehouseCapacity capacity;
  final Map<int, Zone> zones;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.fabClearance,
      ),
      children: [
        InfoRow(
          label: l10n.fieldCode,
          value: summary?.code ?? capacity.code,
          mono: true,
        ),
        InfoRow(label: l10n.siteField, value: summary?.site?.name),
        InfoRow(label: l10n.warehouseAddress, value: summary?.address),
        InfoRow(label: l10n.fieldDescription, value: summary?.description),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.capacityTitle, style: textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: CapacityBars(
              volume: capacity.capacityVolume,
              weight: capacity.capacityWeight,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.capacityZones, style: textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        if (capacity.zones.isEmpty)
          EmptyState(
            icon: Icons.layers_outlined,
            message: l10n.capacityNoZones,
          )
        else
          for (final zone in capacity.zones)
            ZoneTile(
              key: ValueKey(zone.id),
              warehouseId: warehouseId,
              zone: zone,
              details: zones[zone.id],
            ),
      ],
    );
  }
}
