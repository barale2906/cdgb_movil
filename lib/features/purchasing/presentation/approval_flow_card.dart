import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/access/role_repository.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/core/widgets/write_feedback.dart';
import 'package:sga_bojanini/features/purchasing/application/approval_flows.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow.dart';
import 'package:sga_bojanini/features/purchasing/data/approval_flow_repository.dart';
import 'package:sga_bojanini/features/purchasing/presentation/approval_flow_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

class ApprovalFlowCard extends ConsumerWidget {
  const ApprovalFlowCard({required this.flow, super.key});

  final ApprovalFlow flow;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final done = await ref
        .read(approvalFlowActionsProvider.notifier)
        .save(
          ApprovalFlowDraft.from(flow, isActive: !flow.isActive),
          id: flow.id,
        );
    if (!context.mounted) return;
    if (done) {
      AppSnackbar.show(context, l10n.approvalUpdated);
    } else {
      showWriteError(
        context,
        ref,
        error: ref.read(approvalFlowActionsProvider).error,
        timeoutWarning: l10n.writeMaybeSaved,
      );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: l10n.approvalDelete,
      message: l10n.approvalDeleteConfirm(flow.name),
      confirmLabel: l10n.approvalDelete,
      write: () =>
          ref.read(approvalFlowActionsProvider.notifier).delete(flow.id),
      error: () => ref.read(approvalFlowActionsProvider).error,
      done: l10n.approvalDeleted,
      timeoutWarning: l10n.writeMaybeSaved,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final canManage = permissions.can(approvalManagePermission);
    final busy = ref.watch(approvalFlowActionsProvider).isSubmitting;
    final minimum = flow.minimumAmount;
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(flow.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              minimum == null
                  ? l10n.approvalAllOrders
                  : l10n.approvalFrom(AppFormat.cop(minimum)),
            ),
            for (final step in flow.steps)
              Text(
                [
                  '${step.stepOrder}. ${step.role?.name ?? step.roleId}',
                  if (!step.isRequired) l10n.approvalOptionalStep,
                ].join(' · '),
              ),
            if (!flow.isActive)
              StatusChip(label: l10n.statusInactive, kind: StatusKind.error),
          ],
        ),
        trailing: ActionMenu(
          tooltip: l10n.recordOptions(flow.name),
          enabled: !busy,
          actions: [
            if (canManage) ...[
              if (permissions.can(roleViewPermission))
                (
                  label: l10n.recordEdit,
                  run: () => context.push(ApprovalFlowPaths.edit(flow.id)),
                ),
              (
                label: flow.isActive
                    ? l10n.approvalDeactivate
                    : l10n.approvalActivate,
                run: () => _toggle(context, ref),
              ),
              (label: l10n.recordDelete, run: () => _delete(context, ref)),
            ],
          ],
        ),
      ),
    );
  }
}
