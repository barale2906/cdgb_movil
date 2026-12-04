import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/features/catalog/presentation/barcode_list_button.dart';
import 'package:sga_bojanini/features/catalog/presentation/catalog_settings_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/products_tab.dart';
import 'package:sga_bojanini/features/catalog/presentation/suppliers_tab.dart';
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
    final showLabels = permissions.can(productBarcodePermission);

    final content = showSuppliers
        ? const TabBarView(children: [ProductsTab(), SuppliersTab()])
        : const ProductsTab();
    final page = Column(
      children: [
        if (showSuppliers || showSettings || showLabels)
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
                if (showLabels) const BarcodeListButton(),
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
