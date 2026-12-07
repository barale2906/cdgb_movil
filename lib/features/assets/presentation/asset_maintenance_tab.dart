import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/empty_state.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/features/assets/application/maintenance_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_plans_section.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_tile.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Planes periódicos, órdenes e historial de mantenimiento de un activo. Un
/// activo dado de baja solo se consulta.
class AssetMaintenanceTab extends ConsumerWidget {
  const AssetMaintenanceTab({required this.asset, super.key});

  final Asset asset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final orders = ref.watch(assetMaintenancesProvider(asset.id));
    final canSchedule =
        !asset.isRetired &&
        ref
            .watch(permissionServiceProvider)
            .can('activos_mantenimientos.programar');
    return RefreshIndicator(
      onRefresh: () {
        ref.invalidate(maintenancePlansProvider(asset.id));
        return ref.refresh(assetMaintenancesProvider(asset.id).future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          MaintenancePlansSection(
            assetId: asset.id,
            canEdit: !asset.isRetired,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.maintenanceOrdersTitle, style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          if (canSchedule) ...[
            BojaniButton(
              label: l10n.maintenanceScheduleAction,
              icon: Icons.event_available_outlined,
              onPressed: () => unawaited(
                context.push('/assets/${asset.id}/maintenance/new'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          orders.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => ErrorState(
              error: error,
              onRetry: () =>
                  ref.invalidate(assetMaintenancesProvider(asset.id)),
            ),
            data: (items) => items.isEmpty
                ? EmptyState(
                    icon: Icons.build_outlined,
                    message: l10n.maintenanceOrdersEmpty,
                  )
                : Column(
                    children: [
                      for (final item in items)
                        MaintenanceTile(
                          item,
                          showAsset: false,
                          readOnly: asset.isRetired,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
