import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_extra_sections.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/registration_row.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Una variante con sus datos, proveedores y registros sanitarios.
class VariantCard extends ConsumerWidget {
  const VariantCard({required this.product, required this.variant, super.key});

  final GenericProduct product;
  final ProductVariant variant;

  String _name(AppLocalizations l10n) =>
      variant.labBrand ?? variant.brandSku ?? l10n.variantUnbranded;

  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return confirmAndWrite(
      context,
      ref,
      title: l10n.variantDelete,
      message: l10n.variantDeleteConfirm(_name(l10n)),
      confirmLabel: l10n.variantDelete,
      write: () => ref
          .read(productActionsProvider.notifier)
          .deleteVariant(product.id, variant.id),
      error: () => ref.read(productActionsProvider).error,
      done: l10n.variantDeleted,
      timeoutWarning: l10n.writeMaybeSaved,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final busy = ref.watch(productActionsProvider).isSubmitting;
    final asksRegistration =
        (product.classification?.hasSanitaryRegistration ?? false) ||
        variant.sanitaryRegistrations.isNotEmpty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _name(l10n),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                ActionMenu(
                  tooltip: l10n.recordOptions(_name(l10n)),
                  enabled: !busy,
                  actions: [
                    if (permissions.can(variantEditPermission))
                      (
                        label: l10n.recordEdit,
                        run: () => context.push(
                          ProductPaths.editVariant(product.id, variant.id),
                        ),
                      ),
                    if (asksRegistration &&
                        permissions.can(productEditPermission))
                      (
                        label: l10n.registrationNew,
                        run: () => context.push(
                          ProductPaths.newRegistration(product.id, variant.id),
                        ),
                      ),
                    if (permissions.can(variantDeletePermission))
                      (
                        label: l10n.recordDelete,
                        run: () => _delete(context, ref),
                      ),
                  ],
                ),
              ],
            ),
            if (!variant.isActive)
              StatusChip(label: l10n.statusInactive, kind: StatusKind.error),
            InfoRow(label: l10n.variantBrand, value: variant.labBrand),
            InfoRow(
              label: l10n.variantSku,
              value: variant.brandSku,
              mono: true,
            ),
            InfoRow(
              label: l10n.variantPresentation,
              value: variant.commercialPresentation,
            ),
            InfoRow(label: l10n.variantRisk, value: variant.riskLevel),
            InfoRow(label: l10n.variantSerie, value: variant.serieReference),
            InfoRow(label: l10n.variantUsefulLife, value: variant.usefulLife),
            VariantSuppliers(variantId: variant.id),
            for (final registration in variant.sanitaryRegistrations)
              RegistrationRow(
                productId: product.id,
                variantId: variant.id,
                registration: registration,
              ),
          ],
        ),
      ),
    );
  }
}
