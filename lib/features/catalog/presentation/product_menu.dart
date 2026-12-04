import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Editar, ver la etiqueta o eliminar el producto, según permisos.
class ProductMenu extends ConsumerWidget {
  const ProductMenu({required this.product, super.key});

  final GenericProduct product;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final deleted = await confirmAndWrite(
      context,
      ref,
      title: l10n.productDelete,
      message: l10n.productDeleteConfirm(product.name),
      confirmLabel: l10n.productDelete,
      write: () =>
          ref.read(productActionsProvider.notifier).deleteProduct(product.id),
      error: () => ref.read(productActionsProvider).error,
      done: l10n.productDeleted,
      timeoutWarning: l10n.writeMaybeSaved,
    );
    if (deleted) router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final busy = ref.watch(productActionsProvider).isSubmitting;
    return ActionMenu(
      tooltip: l10n.recordOptions(product.name),
      enabled: !busy,
      actions: [
        if (permissions.canAll(productEditPermissions))
          (
            label: l10n.recordEdit,
            run: () => context.push(ProductPaths.edit(product.id)),
          ),
        if (permissions.can(productBarcodePermission) &&
            product.barcode != null)
          (
            label: l10n.barcodeTitle,
            run: () => context.push(ProductPaths.barcode(product.id)),
          ),
        if (permissions.can(productDeletePermission))
          (label: l10n.recordDelete, run: () => _delete(context, ref)),
      ],
    );
  }
}
