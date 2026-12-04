import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/theme/app_tokens.dart';
import 'package:sga_bojanini/core/widgets/bojani_button.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/barcode_providers.dart';
import 'package:sga_bojanini/features/catalog/data/barcode_image.dart';
import 'package:sga_bojanini/features/catalog/data/barcode_repository.dart';
import 'package:sga_bojanini/features/catalog/presentation/barcode_share_button.dart';
import 'package:sga_bojanini/features/catalog/presentation/barcode_view.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Etiqueta de un producto: se lee desde la pantalla o se comparte para
/// imprimirla.
class BarcodePage extends ConsumerWidget {
  const BarcodePage({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final product = ref.watch(productDetailProvider(productId));
    final image = ref.watch(barcodeImageProvider(productId));
    return FormPage(
      title: l10n.barcodeTitle,
      sources: [product, image],
      onRetry: () => ref
        ..invalidate(productDetailProvider(productId))
        ..invalidate(barcodeImageProvider(productId)),
      builder: (_) => _Label(
        product: product.requireValue,
        image: image.requireValue,
      ),
    );
  }
}

class _Label extends ConsumerWidget {
  const _Label({required this.product, required this.image});

  final GenericProduct product;
  final BarcodeImage? image;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = product.barcode ?? '';
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        BarcodeView(name: product.name, code: code, image: image),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.barcodeHelp),
        const SizedBox(height: AppSpacing.md),
        BarcodeShareButton(
          fetch: () => ref.read(barcodeRepositoryProvider).label(product.id),
          fileName: 'etiqueta-${product.id}.html',
          builder: (onPressed) => BojaniButton(
            label: l10n.barcodeShare,
            icon: Icons.share_outlined,
            onPressed: onPressed,
            isLoading: onPressed == null,
          ),
        ),
      ],
    );
  }
}
