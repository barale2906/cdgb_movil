import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/catalog/generic_product.dart';
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/catalog/product_repository.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/catalog/data/product_admin_repository.dart';
import 'package:sga_bojanini/features/catalog/data/product_drafts.dart';

/// Todos los productos, incluidos los inactivos, para administrarlos.
final FutureProviderFamily<List<GenericProduct>, String>
allProductSearchProvider = FutureProvider.autoDispose
    .family<List<GenericProduct>, String>(
      (ref, search) => ref
          .watch(productRepositoryProvider)
          .products(search: search, activeOnly: false),
    );

/// Productos simples activos: los que pueden formar parte de un kit.
final FutureProviderFamily<List<GenericProduct>, String>
simpleProductSearchProvider = FutureProvider.autoDispose
    .family<List<GenericProduct>, String>((ref, search) async {
      final all = await ref.watch(productSearchProvider(search).future);
      return [
        for (final product in all)
          if (product.productType == ProductType.simple) product,
      ];
    });

/// Receta de un kit.
final FutureProviderFamily<List<KitLine>, int> kitLinesProvider = FutureProvider
    .autoDispose
    .family<List<KitLine>, int>(
      (ref, id) => ref.watch(productAdminRepositoryProvider).kitLines(id),
    );

/// Escrituras sobre productos. La ficha y las
/// listas se recargan también tras un error, para ver qué quedó antes de
/// repetir.
class ProductActions extends SubmissionNotifier {
  ProductAdminRepository get _repository =>
      ref.read(productAdminRepositoryProvider);

  /// Crea o actualiza; devuelve el id del producto, o `null` si no se guardó.
  Future<int?> saveProduct(ProductDraft draft, {int? id}) async {
    if (state.isSubmitting) return null;
    final saved = await runValue(
      () => _repository.saveProduct(draft, id: id),
    );
    _reload();
    return saved;
  }

  Future<bool> deleteProduct(int id) =>
      _write(() => _repository.deleteProduct(id));

  Future<bool> saveVariant(int productId, VariantDraft draft, {int? id}) =>
      _write(() => _repository.saveVariant(productId, draft, id: id));

  Future<bool> deleteVariant(int productId, int id) =>
      _write(() => _repository.deleteVariant(productId, id));

  Future<bool> saveRegistration(
    int variantId,
    RegistrationDraft draft, {
    int? id,
  }) => _write(() => _repository.saveRegistration(variantId, draft, id: id));

  Future<bool> deleteRegistration(int variantId, int id) =>
      _write(() => _repository.deleteRegistration(variantId, id));

  Future<bool> attachPresentation(
    int productId,
    int presentationId, {
    required bool isPurchaseDefault,
    int sortOrder = 0,
  }) => _write(
    () => _repository.attachPresentation(
      productId,
      presentationId,
      isPurchaseDefault: isPurchaseDefault,
      sortOrder: sortOrder,
    ),
  );

  Future<bool> detachPresentation(int productId, int presentationId) =>
      _write(() => _repository.detachPresentation(productId, presentationId));

  Future<bool> syncKit(int productId, List<KitLine> lines) =>
      _write(() => _repository.syncKit(productId, lines));

  Future<bool> _write(Future<void> Function() action) async {
    if (state.isSubmitting) return false;
    final done = await run(action);
    _reload();
    return done;
  }

  void _reload() {
    if (!ref.mounted) return;
    ref
      ..invalidate(productSearchProvider)
      ..invalidate(allProductSearchProvider)
      ..invalidate(productDetailProvider)
      ..invalidate(presentationsProvider)
      ..invalidate(kitLinesProvider);
  }
}

final NotifierProvider<ProductActions, SubmissionState> productActionsProvider =
    NotifierProvider.autoDispose<ProductActions, SubmissionState>(
      ProductActions.new,
    );
