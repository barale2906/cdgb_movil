import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Componentes de un kit, con la edición de la receta si hay permiso.
class KitSection extends ConsumerWidget {
  const KitSection({required this.product, super.key});

  final GenericProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canEdit = ref.watch(
      permissionServiceProvider.select((p) => p.can(productEditPermission)),
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            l10n.productKitComponents,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (product.components.isEmpty) Text(l10n.kitNoComponents),
          for (final component in product.components)
            Card(
              child: ListTile(
                title: Text(component.component?.name ?? l10n.notAvailable),
                subtitle: component.component?.barcode == null
                    ? null
                    : Text(component.component!.barcode!),
                trailing: Text(
                  l10n.productKitQuantity(
                    AppFormat.decimal(component.quantityPerKit ?? 0),
                  ),
                ),
              ),
            ),
          if (canEdit)
            OutlinedButton.icon(
              onPressed: () => context.push(ProductPaths.kitRecipe(product.id)),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.kitEditRecipe),
            ),
        ],
      ),
    );
  }
}
