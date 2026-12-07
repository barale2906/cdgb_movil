import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/config/app_environment.dart';
import 'package:sga_bojanini/core/config/app_environment_provider.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/api_error_message.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/features/inventory/application/movement_controller.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Aviso de que el stock entró pero la orden no se actualizó. Exige cerrarlo:
/// repetir la entrada duplicaría el inventario.
Future<void> showOrderNotUpdated(
  BuildContext context,
  WidgetRef ref, {
  required OrderEntryResult result,
  required String orderCode,
}) {
  final l10n = AppLocalizations.of(context);
  final isProd = ref.read(appEnvironmentProvider).env == AppEnv.prod;
  final message = l10n.receptionFailedBody(
    result.document.documentNumber,
    orderCode,
    ApiErrorMessage.of(l10n, result.orderError, isProd: isProd),
  );
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(l10n.receptionFailedTitle),
      content: SingleChildScrollView(child: Text(message)),
      actionsPadding: const EdgeInsets.all(AppSpacing.md),
      actions: [
        BojaniButton(
          label: l10n.actionClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}
