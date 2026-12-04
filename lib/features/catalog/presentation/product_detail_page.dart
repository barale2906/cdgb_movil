import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/utils/formatters.dart';
import 'package:sga_bojanini/core/widgets/error_state.dart';
import 'package:sga_bojanini/core/widgets/info_row.dart';
import 'package:sga_bojanini/core/widgets/offline_banner.dart';
import 'package:sga_bojanini/core/widgets/skeleton.dart';
import 'package:sga_bojanini/core/widgets/status_chip.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_extra_sections.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_menu.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_widgets.dart';
import 'package:sga_bojanini/features/catalog/presentation/variant_section.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Detalle de un producto: datos, niveles de stock, variantes con registro
/// sanitario y componentes del kit.
class ProductDetailPage extends ConsumerWidget {
  const ProductDetailPage({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final product = ref.watch(productDetailProvider(productId));

    return Scaffold(
      appBar: AppBar(
        title: Text(product.value?.name ?? l10n.productDetailTitle),
        actions: [
          if (product.value case final data?) ProductMenu(product: data),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: product.when(
                loading: () => const SkeletonList(),
                error: (error, _) => ErrorState(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(productDetailProvider(productId)),
                ),
                data: (data) => RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(productDetailProvider(productId).future),
                  child: _Content(product: data),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.product});

  final GenericProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final unit = product.baseUnit?.abbreviation ?? '';
    String? level(double? value) =>
        value == null ? null : '${AppFormat.decimal(value)} $unit'.trim();
    final hasLevels = [
      product.minStock,
      product.maxStock,
      product.reorderPoint,
      product.reorderQuantity,
    ].any((value) => value != null);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        ProductChips(product: product),
        if (product.requiresColdChain || product.productType == ProductType.kit)
          const SizedBox(height: AppSpacing.md),
        if (!product.isActive)
          Align(
            alignment: Alignment.centerLeft,
            child: StatusChip(
              label: l10n.statusInactive,
              kind: StatusKind.error,
            ),
          ),
        InfoRow(label: l10n.productBarcode, value: product.barcode, mono: true),
        InfoRow(label: l10n.fieldDescription, value: product.description),
        InfoRow(label: l10n.productCategory, value: product.category?.name),
        InfoRow(
          label: l10n.productClassification,
          value: product.classification?.name,
        ),
        InfoRow(
          label: l10n.productBaseUnit,
          value: _unitLabel(product.baseUnit),
        ),
        InfoRow(
          label: l10n.productPharmaceuticalForm,
          value: product.pharmaceuticalForm,
        ),
        InfoRow(label: l10n.productConcentration, value: product.concentration),
        if (hasLevels) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.productStockLevels, style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          InfoRow(label: l10n.productMinStock, value: level(product.minStock)),
          InfoRow(label: l10n.productMaxStock, value: level(product.maxStock)),
          InfoRow(
            label: l10n.productReorderPoint,
            value: level(product.reorderPoint),
          ),
          InfoRow(
            label: l10n.productReorderQuantity,
            value: level(product.reorderQuantity),
          ),
        ],
        if (product.productType == ProductType.kit)
          _KitAvailability(productId: product.id),
        ExpiringElsewhereSection(productId: product.id),
        if (product.components.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.productKitComponents, style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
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
        ],
        const SizedBox(height: AppSpacing.md),
        VariantSection(product: product),
      ],
    );
  }
}

String? _unitLabel(UnitRef? unit) {
  if (unit == null) return null;
  final abbreviation = unit.abbreviation;
  return abbreviation == null ? unit.name : '${unit.name} ($abbreviation)';
}

/// Cuántos kits se pueden armar hoy con el stock de componentes del almacén
/// activo. Si no se puede consultar, no se muestra: la ficha sigue completa.
class _KitAvailability extends ConsumerWidget {
  const _KitAvailability({required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(kitAvailabilityProvider(productId)).value;
    if (available == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: InfoRow(
        label: l10n.productKitAvailability,
        value: l10n.productKitAvailabilityValue(AppFormat.decimal(available)),
      ),
    );
  }
}
