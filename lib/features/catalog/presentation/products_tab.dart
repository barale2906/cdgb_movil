import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/searchable_list.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/catalog/application/product_admin.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_widgets.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Lista de productos. Quien puede editarlos puede ver también los
/// inactivos (para reactivarlos); quien puede crearlos, dar de alta.
class ProductsTab extends ConsumerStatefulWidget {
  const ProductsTab({super.key});

  @override
  ConsumerState<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends ConsumerState<ProductsTab> {
  bool _withInactive = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final permissions = ref.watch(permissionServiceProvider);
    final canCreate = permissions.can(productCreatePermission);
    return Scaffold(
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              heroTag: 'new-product',
              onPressed: () => unawaited(context.push(ProductPaths.newProduct)),
              icon: const Icon(Icons.add),
              label: Text(l10n.productNew),
            )
          : null,
      body: Column(
        children: [
          if (permissions.can(productEditPermission))
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: FilterChip(
                  label: Text(l10n.catalogShowInactive),
                  selected: _withInactive,
                  onSelected: (value) => setState(() => _withInactive = value),
                ),
              ),
            ),
          Expanded(
            child: SearchableList<GenericProduct>(
              provider: _withInactive
                  ? allProductSearchProvider
                  : productSearchProvider,
              searchHint: l10n.catalogSearchProducts,
              emptyMessage: l10n.catalogEmptyProducts,
              bottomPadding: canCreate
                  ? AppSpacing.fabClearance
                  : AppSpacing.md,
              itemBuilder: (context, product) => _ProductTile(product: product),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

  final GenericProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        minTileHeight: AppSizes.minTouchTarget,
        title: Text(product.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.barcode != null) Text(product.barcode!),
            ProductChips(product: product),
            if (!product.isActive)
              StatusChip(label: l10n.statusInactive, kind: StatusKind.error),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(ProductPaths.detail(product.id)),
      ),
    );
  }
}
