import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/form_fields.dart';
import 'package:sga_bojanini/core/widgets/inline_error.dart';
import 'package:sga_bojanini/features/catalog/presentation/supplier_paths.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Elegir un producto y, de él, la variante que aún no tiene el proveedor.
class ProductVariantFields extends ConsumerWidget {
  const ProductVariantFields({
    required this.productId,
    required this.variantId,
    required this.taken,
    required this.onProduct,
    required this.onVariant,
    super.key,
  });

  final int? productId;
  final int? variantId;
  final Set<int> taken;
  final ValueChanged<int> onProduct;
  final ValueChanged<int?> onVariant;

  Future<void> _pick(BuildContext context) async {
    final product = await context.push<GenericProduct>(
      SupplierPaths.pickProduct,
    );
    if (product != null) onProduct(product.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = productId;
    final product = id == null ? null : ref.watch(productDetailProvider(id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        FormField<void>(
          validator: (_) => productId == null ? l10n.validationRequired : null,
          builder: (state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pick(context),
                icon: const Icon(Icons.search),
                label: Text(product?.value?.name ?? l10n.termsChooseProduct),
              ),
              if (state.errorText != null)
                Text(
                  state.errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
        ...?product?.when(
          loading: () => [const LinearProgressIndicator()],
          error: (error, _) => [
            InlineError(
              error: error,
              onRetry: () => ref.invalidate(productDetailProvider(id!)),
            ),
          ],
          data: (data) {
            final free = {
              for (final variant in data.variants)
                if (!taken.contains(variant.id))
                  variant.id:
                      variant.labBrand ??
                      variant.brandSku ??
                      l10n.variantUnbranded,
            };
            return [
              if (free.isEmpty)
                Text(l10n.termsNoVariants)
              else
                OptionDropdown<int>(
                  label: l10n.termsVariant,
                  options: free,
                  value: variantId,
                  onChanged: onVariant,
                  validator: (value) =>
                      value == null ? l10n.validationRequired : null,
                ),
            ];
          },
        ),
      ],
    );
  }
}

/// Presentación en que compra este proveedor, entre las del producto.
class PresentationChoice extends ConsumerWidget {
  const PresentationChoice({
    required this.productId,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final int productId;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final presentations = ref.watch(presentationsProvider(productId));
    return presentations.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => InlineError(
        error: error,
        onRetry: () => ref.invalidate(presentationsProvider(productId)),
      ),
      data: (items) => OptionDropdown<int>(
        label: l10n.termsPresentation,
        nullLabel: l10n.termsNoPresentation,
        options: {for (final item in items) item.id: item.name},
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
