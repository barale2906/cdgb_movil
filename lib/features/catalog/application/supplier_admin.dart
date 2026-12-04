import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show FutureProviderFamily;
import 'package:sga_bojanini/core/catalog/product_providers.dart';
import 'package:sga_bojanini/core/catalog/supplier.dart';
import 'package:sga_bojanini/core/catalog/supplier_providers.dart';
import 'package:sga_bojanini/core/catalog/supplier_repository.dart';
import 'package:sga_bojanini/core/utils/submission_notifier.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_admin_repository.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_drafts.dart';
import 'package:sga_bojanini/features/catalog/data/supplier_variant.dart';

/// Todos los proveedores, incluidos los inactivos, para administrarlos.
final FutureProviderFamily<List<Supplier>, String> allSupplierSearchProvider =
    FutureProvider.autoDispose.family<List<Supplier>, String>(
      (ref, search) => ref
          .watch(supplierRepositoryProvider)
          .suppliers(search: search, activeOnly: false),
    );

/// Variantes que suministra un proveedor.
final FutureProviderFamily<List<SupplierVariant>, int>
supplierVariantsProvider = FutureProvider.autoDispose
    .family<List<SupplierVariant>, int>(
      (ref, id) => ref.watch(supplierAdminRepositoryProvider).variants(id),
    );

/// Escrituras de proveedores. Las listas se recargan también tras un error,
/// para ver qué quedó antes de repetir.
class SupplierActions extends SubmissionNotifier {
  SupplierAdminRepository get _repository =>
      ref.read(supplierAdminRepositoryProvider);

  /// Crea o actualiza; devuelve el id, o `null` si no se guardó.
  Future<int?> saveSupplier(SupplierDraft draft, {int? id}) =>
      _value(() => _repository.saveSupplier(draft, id: id));

  Future<bool> deleteSupplier(int id) =>
      _write(() => _repository.deleteSupplier(id));

  Future<bool> assign(
    int supplierId,
    int variantId,
    SupplierTermsDraft terms,
  ) => _write(() => _repository.assign(supplierId, variantId, terms));

  Future<bool> updateTerms(
    int supplierId,
    int variantId,
    SupplierTermsDraft terms,
  ) => _write(() => _repository.updateTerms(supplierId, variantId, terms));

  Future<bool> remove(int supplierId, int variantId) =>
      _write(() => _repository.remove(supplierId, variantId));

  Future<CategoryAssignment?> assignCategory(
    int supplierId,
    int categoryId,
    SupplierTermsDraft terms,
  ) => _value(
    () => _repository.assignCategory(supplierId, categoryId, terms),
  );

  Future<int?> removeCategory(int supplierId, int categoryId) =>
      _value(() => _repository.removeCategory(supplierId, categoryId));

  Future<bool> _write(Future<void> Function() action) async =>
      await _value(() async {
        await action();
        return true;
      }) ??
      false;

  Future<T?> _value<T extends Object>(Future<T> Function() action) async {
    if (state.isSubmitting) return null;
    final result = await runValue(action);
    if (ref.mounted) {
      ref
        ..invalidate(supplierSearchProvider)
        ..invalidate(allSupplierSearchProvider)
        ..invalidate(supplierDetailProvider)
        ..invalidate(supplierVariantsProvider)
        ..invalidate(variantSuppliersProvider);
    }
    return result;
  }
}

final NotifierProvider<SupplierActions, SubmissionState>
supplierActionsProvider =
    NotifierProvider.autoDispose<SupplierActions, SubmissionState>(
      SupplierActions.new,
    );
