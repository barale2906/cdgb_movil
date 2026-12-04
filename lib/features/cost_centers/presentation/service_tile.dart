import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/data/medical_service_node.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_paths.dart';
import 'package:sga_bojanini/features/cost_centers/presentation/cost_center_write.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Un servicio con sus procedimientos y las acciones permitidas sobre cada
/// uno.
class ServiceTile extends ConsumerWidget {
  const ServiceTile({required this.service, super.key});

  final MedicalServiceNode service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final canSeePrices = permissions.can(priceViewPermission);
    return Card(
      child: ExpansionTile(
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(service.name),
        subtitle: _Subtitle(service),
        trailing: _ServiceMenu(service: service),
        shape: const Border(),
        children: [
          if (service.children.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(l10n.serviceNoProcedures),
            ),
          for (final procedure in service.children)
            ListTile(
              minTileHeight: AppSizes.minTouchTarget,
              title: Text(procedure.name),
              subtitle: _Subtitle(procedure),
              trailing: _ServiceMenu(service: procedure),
              onTap: canSeePrices
                  ? () => unawaited(
                      context.push(CostCenterPaths.prices(procedure.id)),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle(this.node);

  final MedicalServiceNode node;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (node.code != null) Text(node.code!),
        if (!node.isActive)
          StatusChip(label: l10n.statusInactive, kind: StatusKind.info),
      ],
    );
  }
}

class _ServiceMenu extends ConsumerWidget {
  const _ServiceMenu({required this.service});

  final MedicalServiceNode service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final isProcedure = service.isProcedure;
    return ActionMenu(
      tooltip: l10n.recordOptions(service.name),
      enabled: !ref.watch(costCenterActionsProvider).isSubmitting,
      actions: [
        if (isProcedure && permissions.can(priceViewPermission))
          (
            label: l10n.servicePrices,
            run: () => context.push(CostCenterPaths.prices(service.id)),
          ),
        if (permissions.can(serviceEditPermission))
          (
            label: l10n.recordEdit,
            run: () => context.push(CostCenterPaths.editService(service.id)),
          ),
        if (!isProcedure && permissions.can(serviceCreatePermission))
          (
            label: l10n.serviceAddProcedure,
            run: () => context.push(CostCenterPaths.newProcedure(service.id)),
          ),
        if (permissions.can(serviceDeletePermission))
          (
            label: l10n.recordDelete,
            run: () => confirmCostCenterDelete(
              context,
              ref,
              title: isProcedure ? l10n.procedureDelete : l10n.serviceDelete,
              message: l10n.costCenterDeleteConfirm(service.name),
              done: isProcedure ? l10n.procedureDeleted : l10n.serviceDeleted,
              delete: (repository) => repository.deleteService(service.id),
            ),
          ),
      ],
    );
  }
}
