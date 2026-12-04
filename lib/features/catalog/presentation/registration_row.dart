import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Un registro sanitario y su vigencia, con edición y baja según permisos.
class RegistrationRow extends ConsumerWidget {
  const RegistrationRow({
    required this.productId,
    required this.variantId,
    required this.registration,
    super.key,
  });

  final int productId;
  final int variantId;
  final SanitaryRegistration registration;

  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: l10n.registrationDelete,
      message: l10n.registrationDeleteConfirm(registration.registrationNumber),
      confirmLabel: l10n.registrationDelete,
      write: () => ref
          .read(productActionsProvider.notifier)
          .deleteRegistration(variantId, registration.id),
      error: () => ref.read(productActionsProvider).error,
      done: l10n.registrationDeleted,
      timeoutWarning: l10n.writeMaybeSaved,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canEdit = ref.watch(
      permissionServiceProvider.select((p) => p.can(productEditPermission)),
    );
    final busy = ref.watch(productActionsProvider).isSubmitting;
    final expiry = registration.expiryDate;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${l10n.variantSanitaryRegistration}: '
                  '${registration.registrationNumber}',
                ),
                if (registration.isExpired)
                  StatusChip(
                    label: l10n.sanitaryExpired,
                    kind: StatusKind.error,
                    icon: Icons.error_outline,
                  )
                else if (expiry != null)
                  StatusChip(
                    label: l10n.sanitaryExpiresOn(AppFormat.date(expiry)),
                    kind: StatusKind.success,
                  ),
                if (!registration.isActive)
                  StatusChip(
                    label: l10n.statusInactive,
                    kind: StatusKind.error,
                  ),
              ],
            ),
          ),
          ActionMenu(
            tooltip: l10n.recordOptions(registration.registrationNumber),
            enabled: !busy,
            actions: [
              if (canEdit) ...[
                (
                  label: l10n.recordEdit,
                  run: () => context.push(
                    ProductPaths.editRegistration(
                      productId,
                      variantId,
                      registration.id,
                    ),
                  ),
                ),
                (label: l10n.recordDelete, run: () => _delete(context, ref)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
