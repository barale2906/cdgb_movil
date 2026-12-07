import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/confirm_dialog.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/write_feedback.dart';
import 'package:sga_bojanini/features/assets/application/maintenance_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/features/assets/data/maintenance_requests.dart';
import 'package:sga_bojanini/features/assets/presentation/maintenance_labels.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Planes periódicos del activo. Con permiso de programar y si el activo lo
/// admite ([canEdit]) se pueden agregar, editar y eliminar; el servidor no
/// deja eliminar uno con mantenimientos realizados o en curso.
class MaintenancePlansSection extends ConsumerWidget {
  const MaintenancePlansSection({
    required this.assetId,
    super.key,
    this.canEdit = false,
  });

  final int assetId;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plans = ref.watch(maintenancePlansProvider(assetId));
    final busy = ref.watch(maintenanceActionsProvider).isSubmitting;
    final canProgram =
        canEdit &&
        ref
            .watch(permissionServiceProvider)
            .can('activos_mantenimientos.programar');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.assetMaintenancePlans,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        plans.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => ErrorState(
            error: error,
            onRetry: () => ref.invalidate(maintenancePlansProvider(assetId)),
          ),
          data: (items) => items.isEmpty
              ? Text(l10n.plansEmpty)
              : Column(
                  children: [
                    for (final plan in items)
                      _PlanTile(
                        plan,
                        onEdit: canProgram && !busy
                            ? () => unawaited(
                                context.push(
                                  '/assets/$assetId/plans/${plan.id}/edit',
                                ),
                              )
                            : null,
                        onDelete: canProgram && !busy
                            ? () => unawaited(_delete(context, ref, plan))
                            : null,
                      ),
                  ],
                ),
        ),
        if (canProgram) ...[
          const SizedBox(height: AppSpacing.sm),
          BojaniButton(
            label: l10n.planAdd,
            icon: Icons.add,
            kind: BojaniButtonKind.secondary,
            onPressed: () =>
                unawaited(context.push('/assets/$assetId/plans/new')),
          ),
        ],
      ],
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    MaintenancePlan plan,
  ) async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(maintenanceActionsProvider.notifier);
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.planDelete,
      message: l10n.planDeleteBody(
        maintenanceTypeLabel(l10n, plan.type).toLowerCase(),
      ),
      confirmLabel: l10n.planDelete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final done = await actions.deletePlan(assetId, plan.id);
    if (!context.mounted) return;
    if (done) {
      AppSnackbar.show(context, l10n.planDeleted);
      return;
    }
    showWriteError(
      context,
      ref,
      error: ref.read(maintenanceActionsProvider).error,
      timeoutWarning: l10n.planTimeoutWarning,
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile(this.plan, {this.onEdit, this.onDelete});

  final MaintenancePlan plan;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unit = plan.frequencyUnit == 'months'
        ? l10n.planUnitMonths
        : l10n.planUnitDays;
    final performer =
        Performer.parse(plan.performedByType) == Performer.external
        ? l10n.maintenanceExternal
        : l10n.maintenanceInternal;
    final assigned =
        plan.technician?.name ??
        plan.supplier?.name ??
        l10n.planPerformerPending;
    return Card(
      child: ListTile(
        title: Text(maintenanceTypeLabel(l10n, plan.type)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                l10n.planEvery(plan.frequencyValue ?? 0, unit),
                if (plan.nextDate != null)
                  l10n.planNext(AppFormat.date(plan.nextDate!)),
                if (!plan.isActive) l10n.planInactive,
              ].join(' · '),
            ),
            Text('$performer: $assigned'),
          ],
        ),
        trailing: onEdit == null && onDelete == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.planEdit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    tooltip: l10n.planDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
                ],
              ),
      ),
    );
  }
}
