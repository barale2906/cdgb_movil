import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/catalog/supplier.dart';
import 'package:sga_bojanini/core/catalog/supplier_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/searchable_list.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_settings_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_widgets.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

const _suppliersPermission = 'proveedores.ver';

/// Catálogo: productos y, con permiso, proveedores; y el acceso a las listas
/// de referencia.
class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final showSuppliers = permissions.can(_suppliersPermission);
    final showSettings = permissions.can(catalogViewPermission);

    final content = showSuppliers
        ? const TabBarView(children: [_ProductsTab(), _SuppliersTab()])
        : const _ProductsTab();
    final page = Column(
      children: [
        if (showSuppliers || showSettings)
          Material(
            color: AppColors.surface,
            child: Row(
              children: [
                Expanded(
                  child: showSuppliers
                      ? TabBar(
                          tabs: [
                            Tab(text: l10n.catalogTabProducts),
                            Tab(text: l10n.catalogTabSuppliers),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
                if (showSettings)
                  IconButton(
                    tooltip: l10n.catalogSettingsTitle,
                    icon: const Icon(Icons.tune),
                    onPressed: () =>
                        unawaited(context.push(CatalogSettingsPaths.settings)),
                  ),
              ],
            ),
          ),
        Expanded(child: content),
      ],
    );
    return showSuppliers ? DefaultTabController(length: 2, child: page) : page;
  }
}

class _ProductsTab extends StatelessWidget {
  const _ProductsTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SearchableList<GenericProduct>(
      provider: productSearchProvider,
      searchHint: l10n.catalogSearchProducts,
      emptyMessage: l10n.catalogEmptyProducts,
      itemBuilder: (context, product) => Card(
        child: ListTile(
          minTileHeight: AppSizes.minTouchTarget,
          title: Text(product.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (product.barcode != null) Text(product.barcode!),
              ProductChips(product: product),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/catalog/products/${product.id}'),
        ),
      ),
    );
  }
}

class _SuppliersTab extends StatelessWidget {
  const _SuppliersTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SearchableList<Supplier>(
      provider: supplierSearchProvider,
      searchHint: l10n.catalogSearchSuppliers,
      emptyMessage: l10n.catalogEmptySuppliers,
      itemBuilder: (context, supplier) => Card(
        child: ListTile(
          minTileHeight: AppSizes.minTouchTarget,
          title: Text(supplier.name),
          subtitle: supplier.taxId == null ? null : Text(supplier.taxId!),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/catalog/suppliers/${supplier.id}'),
        ),
      ),
    );
  }
}
