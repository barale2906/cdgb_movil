import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/cost_centers/application/cost_center_admin.dart';
import 'package:sga_bojanini/features/cost_centers/data/cost_center_admin_repository.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Baja confirmada de un elemento de la sección.
Future<bool> confirmCostCenterDelete(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required String done,
  required Future<void> Function(CostCenterAdminRepository) delete,
}) => confirmAndWrite(
  context,
  ref,
  title: title,
  message: message,
  confirmLabel: title,
  write: () => ref.read(costCenterActionsProvider.notifier).write(delete),
  error: () => ref.read(costCenterActionsProvider).error,
  done: done,
  timeoutWarning: AppLocalizations.of(context).writeMaybeSaved,
);
