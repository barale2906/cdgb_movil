import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/admin_list.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_widgets.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Lista de productos, con alta e inactivos según permisos.
class ProductsTab extends ConsumerWidget {
  const ProductsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    return AdminList<GenericProduct>(
      activeProvider: productSearchProvider,
      allProvider: allProductSearchProvider,
      searchHint: l10n.catalogSearchProducts,
      emptyMessage: l10n.catalogEmptyProducts,
      canShowInactive: permissions.can(productEditPermission),
      newLabel: l10n.productNew,
      onNew: permissions.can(productCreatePermission)
          ? () => unawaited(context.push(ProductPaths.newProduct))
          : null,
      titleOf: (product) => product.name,
      subtitleOf: (product) => product.barcode,
      badgesOf: (product) => ProductChips(product: product),
      isActive: (product) => product.isActive,
      onTap: (product) =>
          unawaited(context.push(ProductPaths.detail(product.id))),
    );
  }
}
