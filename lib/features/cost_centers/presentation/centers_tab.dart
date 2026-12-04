import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/cost_center.dart';
import 'package:sga_bojanini/core/catalog/cost_center_providers.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/admin_list.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_paths.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_write.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Centros de costo, con alta, edición y baja según permisos.
class CentersTab extends ConsumerWidget {
  const CentersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final canEdit = permissions.can(costCenterEditPermission);
    final canDelete = permissions.can(costCenterDeletePermission);
    final busy = ref.watch(costCenterActionsProvider).isSubmitting;
    return AdminList<CostCenter>(
      activeProvider: costCenterListProvider,
      allProvider: allCostCenterListProvider,
      searchHint: l10n.costCentersSearchHint,
      emptyMessage: l10n.costCentersEmpty,
      canShowInactive: canEdit,
      newLabel: l10n.costCenterNew,
      onNew: permissions.can(costCenterCreatePermission)
          ? () => unawaited(context.push(CostCenterPaths.newCenter))
          : null,
      titleOf: (center) => center.name,
      subtitleOf: (center) => center.code,
      badgesOf: (center) => StatusChip(
        label: center.isExternal
            ? l10n.costCenterExternal
            : l10n.costCenterInternal,
        kind: center.isExternal ? StatusKind.info : StatusKind.special,
      ),
      isActive: (center) => center.isActive,
      trailingOf: (center) => canEdit || canDelete
          ? ActionMenu(
              tooltip: l10n.recordOptions(center.name),
              enabled: !busy,
              actions: [
                if (canEdit)
                  (
                    label: l10n.recordEdit,
                    run: () => context.push(
                      CostCenterPaths.editCenter(center.id),
                    ),
                  ),
                if (canDelete)
                  (
                    label: l10n.recordDelete,
                    run: () => confirmCostCenterDelete(
                      context,
                      ref,
                      title: l10n.costCenterDelete,
                      message: l10n.costCenterDeleteConfirm(center.name),
                      done: l10n.costCenterDeleted,
                      delete: (repository) =>
                          repository.deleteCenter(center.id),
                    ),
                  ),
              ],
            )
          : null,
    );
  }
}
