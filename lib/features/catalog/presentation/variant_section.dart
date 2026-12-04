import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/auth/permission_service.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_paths.dart';
import 'package:sga_bojanini/features/catalog/presentation/variant_card.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Variantes (marcas) de un producto, con el alta si hay permiso.
class VariantSection extends ConsumerWidget {
  const VariantSection({required this.product, super.key});

  final GenericProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    // Un kit no tiene marcas propias: las tienen sus componentes.
    final canAdd =
        product.productType == ProductType.simple &&
        ref.watch(
          permissionServiceProvider.select(
            (p) => p.can(variantCreatePermission),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(l10n.productVariants, style: textTheme.titleSmall),
        if (product.variants.isEmpty)
          Text(l10n.productNoVariants, style: textTheme.bodyMedium),
        for (final variant in product.variants)
          VariantCard(product: product, variant: variant),
        if (canAdd)
          OutlinedButton.icon(
            onPressed: () => context.push(ProductPaths.newVariant(product.id)),
            icon: const Icon(Icons.add),
            label: Text(l10n.variantNew),
          ),
      ],
    );
  }
}
