import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/sites/site_paths.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/warehouse/active_warehouse.dart';
import 'package:sga_bojanini/core/warehouse/warehouse_summary.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/search_field.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/warehouse/presentation/warehouse_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Lista de los almacenes asignados al usuario, con búsqueda por nombre,
/// código o sede, alta de almacenes y acceso a la gestión de sedes.
class WarehousesPage extends ConsumerStatefulWidget {
  const WarehousesPage({super.key});

  @override
  ConsumerState<WarehousesPage> createState() => _WarehousesPageState();
}

class _WarehousesPageState extends ConsumerState<WarehousesPage> {
  String _query = '';

  bool _matches(WarehouseSummary warehouse) {
    final text = [
      warehouse.name,
      warehouse.code,
      warehouse.site?.name,
    ].nonNulls.join(' ').toLowerCase();
    return text.contains(_query.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final warehouses = ref.watch(warehousesProvider);
    final canCreate = ref.watch(
      permissionServiceProvider.select((p) => p.can('almacenes.crear')),
    );

    return Scaffold(
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () =>
                  unawaited(context.push(WarehousePaths.newWarehouse)),
              icon: const Icon(Icons.add),
              label: Text(l10n.warehouseNew),
            )
          : null,
      body: warehouses.when(
        loading: () => const SkeletonList(),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(warehousesProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return Column(
              children: [
                const _SitesButton(),
                Expanded(
                  child: EmptyState(
                    icon: Icons.warehouse_outlined,
                    message: l10n.warehouseEmpty,
                  ),
                ),
              ],
            );
          }
          final found = items.where(_matches).toList();
          return Column(
            children: [
              const _SitesButton(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: SearchField(
                  hint: l10n.warehouseSearch,
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: found.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off,
                        message: l10n.warehouseNoMatch,
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(warehousesProvider.future),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.fabClearance,
                          ),
                          itemCount: found.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (_, index) =>
                              _WarehouseCard(found[index]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Acceso a la gestión de sedes, para quien pueda crearlas, editarlas o
/// eliminarlas.
class _SitesButton extends ConsumerWidget {
  const _SitesButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = ref.watch(
      permissionServiceProvider.select((p) => p.canAny(manageSitePermissions)),
    );
    if (!canManage) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: OutlinedButton.icon(
          onPressed: () => unawaited(context.push(SitePaths.list)),
          icon: const Icon(Icons.edit_location_alt_outlined),
          label: Text(AppLocalizations.of(context).sitesTitle),
        ),
      ),
    );
  }
}

class _WarehouseCard extends StatelessWidget {
  const _WarehouseCard(this.warehouse);

  final WarehouseSummary warehouse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = [warehouse.code, warehouse.site?.name].nonNulls.join(' · ');
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        leading: const Icon(Icons.warehouse_outlined),
        title: Text(warehouse.name),
        subtitle: detail.isEmpty ? null : Text(detail),
        trailing: StatusChip(
          label: warehouse.isActive ? l10n.statusActive : l10n.statusInactive,
          kind: warehouse.isActive ? StatusKind.success : StatusKind.error,
        ),
        onTap: () =>
            unawaited(context.push(WarehousePaths.detail(warehouse.id))),
      ),
    );
  }
}
