import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/confirm_dialog.dart';
import 'package:sga_bojanini/core/widgets/text_prompt_dialog.dart';
import 'package:sga_bojanini/core/widgets/write_feedback.dart';
import 'package:sga_bojanini/features/assets/application/maintenance_providers.dart';
import 'package:sga_bojanini/features/assets/data/asset_maintenance.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Qué puede hacer el usuario con una orden, según su estado y sus permisos.
class MaintenanceAbilities {
  MaintenanceAbilities(PermissionService permissions, AssetMaintenance item)
    : start =
          item.canStart && permissions.can('activos_mantenimientos.ejecutar'),
      complete =
          item.canComplete &&
          permissions.can('activos_mantenimientos.ejecutar'),
      reschedule =
          item.canStart && permissions.can('activos_mantenimientos.programar'),
      cancel =
          item.canCancel && permissions.can('activos_mantenimientos.cancelar');

  final bool start;
  final bool complete;
  final bool reschedule;
  final bool cancel;
}

/// Menú de una orden en las listas. Con [readOnly] (activo dado de baja) solo
/// queda el reporte.
List<MenuAction> maintenanceMenuActions(
  BuildContext context,
  WidgetRef ref,
  AssetMaintenance item, {
  bool readOnly = false,
}) {
  final l10n = AppLocalizations.of(context);
  final can = MaintenanceAbilities(ref.read(permissionServiceProvider), item);
  MenuAction open(String label, String screen) => (
    label: label,
    run: () => context.push('/maintenance/${item.id}/$screen'),
  );
  return [
    if (!readOnly && can.start)
      (
        label: l10n.maintenanceStart,
        run: () => startMaintenance(context, ref, item),
      ),
    if (!readOnly && can.complete) open(l10n.maintenanceComplete, 'complete'),
    if (!readOnly && can.reschedule)
      open(l10n.maintenanceRescheduleAction, 'reschedule'),
    if (!readOnly && can.cancel)
      (
        label: l10n.maintenanceCancel,
        run: () => cancelMaintenance(context, ref, item),
      ),
    open(l10n.maintenanceReport, 'report'),
  ];
}

Future<void> startMaintenance(
  BuildContext context,
  WidgetRef ref,
  AssetMaintenance item,
) async {
  final l10n = AppLocalizations.of(context);
  final actions = ref.read(maintenanceActionsProvider.notifier);
  final confirmed = await ConfirmDialog.show(
    context,
    title: l10n.maintenanceStartTitle,
    message: l10n.maintenanceStartBody,
    confirmLabel: l10n.maintenanceStart,
  );
  if (!confirmed || !context.mounted) return;
  final done = await actions.start(item.id);
  if (context.mounted) _report(context, ref, done, l10n.maintenanceStarted);
}

Future<void> cancelMaintenance(
  BuildContext context,
  WidgetRef ref,
  AssetMaintenance item,
) async {
  final l10n = AppLocalizations.of(context);
  final actions = ref.read(maintenanceActionsProvider.notifier);
  final reason = await promptText(
    context,
    title: l10n.maintenanceCancelTitle,
    confirmLabel: l10n.maintenanceCancel,
    fieldLabel: l10n.transferCancelReason,
    destructive: true,
    required: true,
  );
  if (reason == null || !context.mounted) return;
  final done = await actions.cancel(item.id, reason);
  if (context.mounted) _report(context, ref, done, l10n.maintenanceCancelled);
}

void _report(
  BuildContext context,
  WidgetRef ref,
  bool done,
  String successMessage,
) {
  if (done) {
    AppSnackbar.show(context, successMessage);
    return;
  }
  showWriteError(
    context,
    ref,
    error: ref.read(maintenanceActionsProvider).error,
    timeoutWarning: AppLocalizations.of(context).maintenanceTimeoutWarning,
  );
}
