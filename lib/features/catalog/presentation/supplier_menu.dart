import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/supplier.dart';
import 'package:sga_bojanini/core/widgets/action_menu.dart';
import 'package:sga_bojanini/core/widgets/confirm_write.dart';
import 'package:sga_bojanini/features/catalog/application/supplier_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_settings_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Acciones sobre un proveedor, según permisos.
class SupplierMenu extends ConsumerWidget {
  const SupplierMenu({required this.supplier, super.key});

  final Supplier supplier;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final deleted = await confirmAndWrite(
      context,
      ref,
      title: l10n.supplierDelete,
      message: l10n.supplierDeleteConfirm(supplier.name),
      confirmLabel: l10n.supplierDelete,
      write: () => ref
          .read(supplierActionsProvider.notifier)
          .deleteSupplier(supplier.id),
      error: () => ref.read(supplierActionsProvider).error,
      done: l10n.supplierDeleted,
      timeoutWarning: l10n.writeMaybeSaved,
    );
    if (deleted) router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final busy = ref.watch(supplierActionsProvider).isSubmitting;
    final canEdit = permissions.canAll(supplierEditPermissions);
    // La asignación por categoría necesita leer las categorías.
    final byCategory = canEdit && permissions.can(catalogViewPermission);
    return ActionMenu(
      tooltip: l10n.recordOptions(supplier.name),
      enabled: !busy,
      actions: [
        if (canEdit)
          (
            label: l10n.recordEdit,
            run: () => context.push(SupplierPaths.edit(supplier.id)),
          ),
        if (byCategory) ...[
          (
            label: l10n.supplierAssignCategory,
            run: () => context.push(SupplierPaths.assignCategory(supplier.id)),
          ),
          (
            label: l10n.supplierRemoveCategory,
            run: () => context.push(SupplierPaths.removeCategory(supplier.id)),
          ),
        ],
        if (permissions.can(supplierDeletePermission))
          (label: l10n.recordDelete, run: () => _delete(context, ref)),
      ],
    );
  }
}
