import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/supplier.dart';
import 'package:sga_bojanini/core/catalog/supplier_providers.dart';
import 'package:sga_bojanini/features/catalog/application/supplier_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/admin_list.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Lista de proveedores, con alta e inactivos según permisos.
class SuppliersTab extends ConsumerWidget {
  const SuppliersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    return AdminList<Supplier>(
      activeProvider: supplierSearchProvider,
      allProvider: allSupplierSearchProvider,
      searchHint: l10n.catalogSearchSuppliers,
      emptyMessage: l10n.catalogEmptySuppliers,
      canShowInactive: permissions.can(supplierEditPermission),
      newLabel: l10n.supplierNew,
      onNew: permissions.can(supplierCreatePermission)
          ? () => unawaited(context.push(SupplierPaths.newSupplier))
          : null,
      titleOf: (supplier) => supplier.name,
      subtitleOf: (supplier) => supplier.taxId,
      isActive: (supplier) => supplier.isActive,
      onTap: (supplier) =>
          unawaited(context.push(SupplierPaths.detail(supplier.id))),
    );
  }
}
