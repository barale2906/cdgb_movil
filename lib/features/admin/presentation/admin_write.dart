import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/admin/application/admin_providers.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Baja confirmada de un usuario o un rol.
Future<bool> confirmAdminDelete(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required String done,
  required Future<bool> Function(AdminActions actions) delete,
}) => confirmAndWrite(
  context,
  ref,
  title: title,
  message: message,
  confirmLabel: title,
  write: () => delete(ref.read(adminActionsProvider.notifier)),
  error: () => ref.read(adminActionsProvider).error,
  done: done,
  timeoutWarning: AppLocalizations.of(context).writeMaybeSaved,
);
