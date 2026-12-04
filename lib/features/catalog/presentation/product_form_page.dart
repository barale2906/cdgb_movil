import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/widgets/form_page.dart';
import 'package:sga_bojanini/features/catalog/application/catalog_settings_providers.dart';
import 'package:sga_bojanini/features/catalog/presentation/product_form.dart';
import 'package:sga_bojanini/l10n/app_localizations.dart';

/// Crear (sin [productId]) o editar un producto.
class ProductFormPage extends ConsumerWidget {
  const ProductFormPage({super.key, this.productId});

  final int? productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = productId;
    final categories = ref.watch(categorySearchProvider(''));
    final units = ref.watch(unitSearchProvider(''));
    final classifications = ref.watch(classificationSearchProvider(''));
    final current = id == null ? null : ref.watch(productDetailProvider(id));
    return FormPage(
      title: id == null ? l10n.productNew : l10n.productEditTitle,
      sources: [categories, units, classifications, ?current],
      onRetry: () => ref
        ..invalidate(categorySearchProvider)
        ..invalidate(unitSearchProvider)
        ..invalidate(classificationSearchProvider)
        ..invalidate(productDetailProvider),
      builder: (_) => ProductForm(
        product: current?.value,
        categories: categories.requireValue,
        units: units.requireValue,
        classifications: classifications.requireValue,
      ),
    );
  }
}
