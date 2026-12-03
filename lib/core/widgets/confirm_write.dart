import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/network/api_exception.dart';
import 'package:sga_bojanini/core/widgets/app_snackbar.dart';
import 'package:sga_bojanini/core/widgets/confirm_dialog.dart';
import 'package:sga_bojanini/core/widgets/write_feedback.dart';

/// Pide confirmación, ejecuta la escritura y avisa cómo terminó. Devuelve
/// `true` solo si se confirmó y el servidor la aceptó.
Future<bool> confirmAndWrite(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required String confirmLabel,
  required Future<bool> Function() write,
  required ApiException? Function() error,
  required String done,
  required String timeoutWarning,
  bool destructive = true,
}) async {
  final confirmed = await ConfirmDialog.show(
    context,
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    destructive: destructive,
  );
  if (!confirmed || !context.mounted) return false;
  final saved = await write();
  if (!context.mounted) return saved;
  if (saved) {
    AppSnackbar.show(context, done);
  } else {
    showWriteError(
      context,
      ref,
      error: error(),
      timeoutWarning: timeoutWarning,
    );
  }
  return saved;
}
